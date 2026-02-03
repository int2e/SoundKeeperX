import AudioToolbox
import Foundation

// EN: Audio engine that renders a generated signal to a specific output device.
// ZH: 将生成信号渲染到指定输出设备的音频引擎。
final class DeviceAudioEngine {
    let device: AudioDevice

    private var audioUnit: AudioUnit?
    private var generator: AudioSignalGenerator

    private(set) var isRunning: Bool = false
    private(set) var lastError: EngineError?

    // EN: Build a generator tied to the device's sample rate and channels.
    // ZH: 根据设备采样率与声道数构建信号发生器。
    init(device: AudioDevice, settings: AudioSettings) {
        self.device = device
        self.generator = AudioSignalGenerator(sampleRate: device.sampleRate, channels: device.channels, settings: settings)
    }

    // EN: Start the AudioUnit graph if not already running.
    // ZH: 若未运行则启动 AudioUnit 图。
    func start() -> Bool {
        if isRunning { return true }
        let status = setupAudioUnit()
        isRunning = (status == noErr)
        return isRunning
    }

    // EN: Stop and dispose the AudioUnit.
    // ZH: 停止并释放 AudioUnit。
    func stop() {
        guard let unit = audioUnit else { return }
        AudioOutputUnitStop(unit)
        AudioUnitUninitialize(unit)
        AudioComponentInstanceDispose(unit)
        audioUnit = nil
        isRunning = false
    }

    // EN: Configure HAL output AudioUnit for the selected device.
    // ZH: 为指定设备配置 HAL 输出 AudioUnit。
    private func setupAudioUnit() -> OSStatus {
        var desc = AudioComponentDescription(
            componentType: kAudioUnitType_Output,
            componentSubType: kAudioUnitSubType_HALOutput,
            componentManufacturer: kAudioUnitManufacturer_Apple,
            componentFlags: 0,
            componentFlagsMask: 0
        )

        guard let component = AudioComponentFindNext(nil, &desc) else {
            lastError = EngineError(key: "error.audio_component_not_found", detail: nil)
            return -1
        }

        var unit: AudioUnit?
        var status = AudioComponentInstanceNew(component, &unit)
        guard status == noErr, let unit else {
            lastError = EngineError(key: "error.audio_component_new_failed", detail: osStatusString(status))
            return status
        }

        // EN: Record error, clean up, and return status.
        // ZH: 记录错误、清理资源并返回状态。
        func fail(_ status: OSStatus, _ key: String) -> OSStatus {
            lastError = EngineError(key: key, detail: osStatusString(status))
            AudioComponentInstanceDispose(unit)
            audioUnit = nil
            return status
        }

        var enableIO: UInt32 = 1
        status = AudioUnitSetProperty(
            unit,
            kAudioOutputUnitProperty_EnableIO,
            kAudioUnitScope_Output,
            0,
            &enableIO,
            UInt32(MemoryLayout<UInt32>.size)
        )
        guard status == noErr else { return fail(status, "error.enable_output_failed") }

        var disableIO: UInt32 = 0
        status = AudioUnitSetProperty(
            unit,
            kAudioOutputUnitProperty_EnableIO,
            kAudioUnitScope_Input,
            1,
            &disableIO,
            UInt32(MemoryLayout<UInt32>.size)
        )
        guard status == noErr else { return fail(status, "error.disable_input_failed") }

        var deviceID = device.id
        status = AudioUnitSetProperty(
            unit,
            kAudioOutputUnitProperty_CurrentDevice,
            kAudioUnitScope_Global,
            0,
            &deviceID,
            UInt32(MemoryLayout<AudioObjectID>.size)
        )
        guard status == noErr else { return fail(status, "error.set_device_failed") }

        let channels = UInt32(max(1, device.channels))
        var streamFormat = AudioStreamBasicDescription(
            mSampleRate: device.sampleRate,
            mFormatID: kAudioFormatLinearPCM,
            mFormatFlags: kAudioFormatFlagsNativeFloatPacked | kAudioFormatFlagIsNonInterleaved,
            mBytesPerPacket: 4,
            mFramesPerPacket: 1,
            mBytesPerFrame: 4,
            mChannelsPerFrame: channels,
            mBitsPerChannel: 32,
            mReserved: 0
        )

        status = AudioUnitSetProperty(
            unit,
            kAudioUnitProperty_StreamFormat,
            kAudioUnitScope_Input,
            0,
            &streamFormat,
            UInt32(MemoryLayout<AudioStreamBasicDescription>.size)
        )
        guard status == noErr else { return fail(status, "error.set_stream_format_failed") }

        // EN: Render callback drives sample generation.
        // ZH: 渲染回调用于驱动采样生成。
        let refCon = UnsafeMutableRawPointer(Unmanaged.passUnretained(self).toOpaque())
        var callback = AURenderCallbackStruct(
            inputProc: renderCallback,
            inputProcRefCon: refCon
        )

        status = AudioUnitSetProperty(
            unit,
            kAudioUnitProperty_SetRenderCallback,
            kAudioUnitScope_Input,
            0,
            &callback,
            UInt32(MemoryLayout<AURenderCallbackStruct>.size)
        )
        guard status == noErr else { return fail(status, "error.set_render_callback_failed") }

        status = AudioUnitInitialize(unit)
        guard status == noErr else { return fail(status, "error.audio_unit_initialize_failed") }

        status = AudioOutputUnitStart(unit)
        guard status == noErr else { return fail(status, "error.audio_output_start_failed") }

        audioUnit = unit
        lastError = nil
        return noErr
    }

    private let renderCallback: AURenderCallback = { inRefCon, _, _, _, inNumberFrames, ioData in
        let engine = Unmanaged<DeviceAudioEngine>.fromOpaque(inRefCon).takeUnretainedValue()
        guard let ioData else { return noErr }
        let bufferList = UnsafeMutableAudioBufferListPointer(ioData)
        engine.generator.render(bufferList: bufferList, frameCount: Int(inNumberFrames))
        return noErr
    }
}
