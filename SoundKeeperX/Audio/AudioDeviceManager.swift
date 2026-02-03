import Combine
import CoreAudio
import Foundation

// EN: Audio device model.
// ZH: 音频设备模型。
struct AudioDevice: Identifiable, Equatable {
    let id: AudioObjectID
    let uid: String
    let name: String
    let transportType: UInt32
    let sampleRate: Double
    let channels: Int

    var isOutput: Bool { channels > 0 }
    var isDigital: Bool { AudioDeviceManager.isDigitalTransport(transportType) }
}

// EN: Enumerates audio devices and tracks the default output device.
// ZH: 枚举音频设备并跟踪默认输出设备。
final class AudioDeviceManager: ObservableObject {
    @Published private(set) var devices: [AudioDevice] = []
    @Published private(set) var defaultOutputID: AudioObjectID = 0

    private var devicesListener: AudioObjectPropertyListenerBlock?
    private var defaultListener: AudioObjectPropertyListenerBlock?

    // EN: Start device scanning and install CoreAudio listeners.
    // ZH: 开始扫描设备并安装 CoreAudio 监听器。
    func start() {
        refreshDevices()
        installListeners()
    }

    deinit {
        removeListeners()
    }

    // EN: Resolve which output devices are active based on selection mode.
    // ZH: 根据选择模式解析当前应使用的输出设备。
    func resolveActiveDevices(
        mode: SelectionMode,
        customUIDs: Set<String>,
        defaultOutputID: AudioObjectID
    ) -> [AudioDevice] {
        let outputs = devices.filter { $0.isOutput }
        guard !outputs.isEmpty else { return [] }

        switch mode {
        case .primary:
            if let match = outputs.first(where: { $0.id == defaultOutputID }) {
                return [match]
            }
            return [outputs[0]]
        case .all:
            return outputs
        case .digital:
            return outputs.filter { $0.isDigital }
        case .analog:
            return outputs.filter { !$0.isDigital }
        case .custom:
            let selected = outputs.filter { customUIDs.contains($0.uid) }
            if selected.isEmpty {
                if let match = outputs.first(where: { $0.id == defaultOutputID }) {
                    return [match]
                }
                return [outputs[0]]
            }
            return selected
        }
    }

    // EN: Heuristic for digital vs. analog transports.
    // ZH: 数字/模拟传输类型的判断。
    static func isDigitalTransport(_ transportType: UInt32) -> Bool {
        switch transportType {
        case kAudioDeviceTransportTypeHDMI,
             kAudioDeviceTransportTypeDisplayPort,
             kAudioDeviceTransportTypeUSB,
             kAudioDeviceTransportTypeBluetooth,
             kAudioDeviceTransportTypeBluetoothLE,
             kAudioDeviceTransportTypeAirPlay,
             kAudioDeviceTransportTypeThunderbolt,
             kAudioDeviceTransportTypeFireWire,
             kAudioDeviceTransportTypePCI:
            return true
        default:
            return false
        }
    }

    // EN: Fetch device list and default output.
    // ZH: 获取设备列表和默认输出设备。
    private func refreshDevices() {
        let deviceIDs = fetchDeviceIDs()
        var results: [AudioDevice] = []
        results.reserveCapacity(deviceIDs.count)

        for id in deviceIDs {
            guard let name = fetchDeviceName(id),
                  let uid = fetchDeviceUID(id) else {
                continue
            }
            let transport = fetchTransportType(id)
            let channels = fetchOutputChannelCount(id)
            let sampleRate = fetchSampleRate(id)

            let device = AudioDevice(
                id: id,
                uid: uid,
                name: name,
                transportType: transport,
                sampleRate: sampleRate,
                channels: channels
            )
            results.append(device)
        }

        devices = results.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        defaultOutputID = fetchDefaultOutputDeviceID()
    }

    // EN: Listen for device list and default output changes.
    // ZH: 监听设备列表和默认输出变化。
    private func installListeners() {
        let systemObjectID = AudioObjectID(kAudioObjectSystemObject)
        var devicesAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var defaultAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        devicesListener = { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.refreshDevices()
            }
        }

        defaultListener = { [weak self] _, _ in
            DispatchQueue.main.async {
                self?.defaultOutputID = self?.fetchDefaultOutputDeviceID() ?? 0
            }
        }

        if let devicesListener {
            AudioObjectAddPropertyListenerBlock(systemObjectID, &devicesAddress, DispatchQueue.main, devicesListener)
        }

        if let defaultListener {
            AudioObjectAddPropertyListenerBlock(systemObjectID, &defaultAddress, DispatchQueue.main, defaultListener)
        }
    }

    // EN: Remove CoreAudio property listeners.
    // ZH: 移除 CoreAudio 属性监听。
    private func removeListeners() {
        let systemObjectID = AudioObjectID(kAudioObjectSystemObject)
        var devicesAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var defaultAddress = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        if let devicesListener {
            AudioObjectRemovePropertyListenerBlock(systemObjectID, &devicesAddress, DispatchQueue.main, devicesListener)
        }
        if let defaultListener {
            AudioObjectRemovePropertyListenerBlock(systemObjectID, &defaultAddress, DispatchQueue.main, defaultListener)
        }
    }

    private func fetchDeviceIDs() -> [AudioObjectID] {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDevices,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var dataSize: UInt32 = 0
        let status = AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &dataSize)
        guard status == noErr else { return [] }

        let count = Int(dataSize) / MemoryLayout<AudioObjectID>.size
        var deviceIDs = Array(repeating: AudioObjectID(0), count: count)

        let status2 = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &dataSize, &deviceIDs)
        guard status2 == noErr else { return [] }

        return deviceIDs
    }

    private func fetchDefaultOutputDeviceID() -> AudioObjectID {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioHardwarePropertyDefaultOutputDevice,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var deviceID = AudioObjectID(0)
        var dataSize = UInt32(MemoryLayout<AudioObjectID>.size)
        let status = AudioObjectGetPropertyData(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &dataSize, &deviceID)
        guard status == noErr else { return 0 }
        return deviceID
    }

    private func fetchDeviceName(_ id: AudioObjectID) -> String? {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDeviceNameCFString,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var unmanaged: Unmanaged<CFString>?
        var dataSize = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        let status = AudioObjectGetPropertyData(id, &address, 0, nil, &dataSize, &unmanaged)
        guard status == noErr, let unmanaged else { return nil }
        return unmanaged.takeUnretainedValue() as String
    }

    private func fetchDeviceUID(_ id: AudioObjectID) -> String? {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyDeviceUID,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var unmanaged: Unmanaged<CFString>?
        var dataSize = UInt32(MemoryLayout<Unmanaged<CFString>?>.size)
        let status = AudioObjectGetPropertyData(id, &address, 0, nil, &dataSize, &unmanaged)
        guard status == noErr, let unmanaged else { return nil }
        return unmanaged.takeUnretainedValue() as String
    }

    private func fetchTransportType(_ id: AudioObjectID) -> UInt32 {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyTransportType,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var transport: UInt32 = kAudioDeviceTransportTypeUnknown
        var dataSize = UInt32(MemoryLayout<UInt32>.size)
        let status = AudioObjectGetPropertyData(id, &address, 0, nil, &dataSize, &transport)
        guard status == noErr else { return kAudioDeviceTransportTypeUnknown }
        return transport
    }

    private func fetchSampleRate(_ id: AudioObjectID) -> Double {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyNominalSampleRate,
            mScope: kAudioObjectPropertyScopeGlobal,
            mElement: kAudioObjectPropertyElementMain
        )

        var rate: Double = 44100
        var dataSize = UInt32(MemoryLayout<Double>.size)
        let status = AudioObjectGetPropertyData(id, &address, 0, nil, &dataSize, &rate)
        guard status == noErr else { return 44100 }
        return rate
    }

    private func fetchOutputChannelCount(_ id: AudioObjectID) -> Int {
        var address = AudioObjectPropertyAddress(
            mSelector: kAudioDevicePropertyStreamConfiguration,
            mScope: kAudioDevicePropertyScopeOutput,
            mElement: kAudioObjectPropertyElementMain
        )

        var dataSize: UInt32 = 0
        let status = AudioObjectGetPropertyDataSize(id, &address, 0, nil, &dataSize)
        guard status == noErr else { return 0 }

        let rawPointer = UnsafeMutableRawPointer.allocate(
            byteCount: Int(dataSize),
            alignment: MemoryLayout<AudioBufferList>.alignment
        )
        defer { rawPointer.deallocate() }

        let bufferListPointer = rawPointer.bindMemory(to: AudioBufferList.self, capacity: 1)

        let status2 = AudioObjectGetPropertyData(id, &address, 0, nil, &dataSize, bufferListPointer)
        guard status2 == noErr else { return 0 }

        let bufferList = UnsafeMutableAudioBufferListPointer(bufferListPointer)
        var channels = 0
        for buffer in bufferList {
            channels += Int(buffer.mNumberChannels)
        }
        return channels
    }
}
