import Combine
import Foundation

// EN: Central app state and settings persistence.
// ZH: 应用核心状态与设置持久化。
@MainActor
final class AppState: ObservableObject {
    @Published var isEnabled: Bool { didSet { persistSettings(); refreshEngines() } }
    @Published var selectionMode: SelectionMode { didSet { persistSettings(); refreshEngines() } }
    @Published var streamType: StreamType { didSet { persistSettings(); refreshEngines() } }
    @Published var freqHz: Double { didSet { persistSettings(); refreshEngines() } }
    @Published var amplitudePct: Double { didSet { persistSettings(); refreshEngines() } }
    @Published var onSeconds: Double { didSet { persistSettings(); refreshEngines() } }
    @Published var offSeconds: Double { didSet { persistSettings(); refreshEngines() } }
    @Published var fadeSeconds: Double { didSet { persistSettings(); refreshEngines() } }
    @Published var customDeviceUIDs: Set<String> { didSet { persistSettings(); refreshEngines() } }
    @Published var launchAtLogin: Bool { didSet { persistSettings(); updateLoginItem() } }
    @Published var language: AppLanguage { didSet { persistSettings() } }

    @Published private(set) var devices: [AudioDevice] = []
    @Published private(set) var activeDevices: [AudioDevice] = []
    @Published private(set) var engineStatuses: [EngineStatus] = []

    // EN: Device discovery + engine control + login item management.
    // ZH: 设备发现 + 引擎控制 + 登录启动管理。
    let deviceManager = AudioDeviceManager()
    let engineManager = AudioEngineManager()
    let loginManager = LoginItemManager()

    private var cancellables = Set<AnyCancellable>()
    private var isInitializing = true

    // EN: Load defaults, start device tracking, and apply initial engines.
    // ZH: 读取默认值，启动设备监听并应用初始引擎。
    init() {
        let defaults = UserDefaults.standard
        isEnabled = defaults.object(forKey: UserDefaultsKeys.isEnabled) as? Bool ?? Defaults.isEnabled
        selectionMode = SelectionMode(rawValue: defaults.string(forKey: UserDefaultsKeys.selectionMode) ?? "") ?? Defaults.selectionMode
        streamType = StreamType(rawValue: defaults.string(forKey: UserDefaultsKeys.streamType) ?? "") ?? Defaults.streamType
        freqHz = defaults.object(forKey: UserDefaultsKeys.freqHz) as? Double ?? Defaults.freqHz
        amplitudePct = defaults.object(forKey: UserDefaultsKeys.amplitudePct) as? Double ?? Defaults.amplitudePct
        onSeconds = defaults.object(forKey: UserDefaultsKeys.onSeconds) as? Double ?? Defaults.onSeconds
        offSeconds = defaults.object(forKey: UserDefaultsKeys.offSeconds) as? Double ?? Defaults.offSeconds
        fadeSeconds = defaults.object(forKey: UserDefaultsKeys.fadeSeconds) as? Double ?? Defaults.fadeSeconds
        let storedUIDs = defaults.array(forKey: UserDefaultsKeys.customDeviceUIDs) as? [String] ?? []
        customDeviceUIDs = Set(storedUIDs)

        let storedLogin = defaults.object(forKey: UserDefaultsKeys.launchAtLogin) as? Bool
        launchAtLogin = storedLogin ?? loginManager.isEnabled
        language = AppLanguage(rawValue: defaults.string(forKey: UserDefaultsKeys.language) ?? "") ?? Defaults.language

        isInitializing = false

        deviceManager.start()
        bindDeviceUpdates()
        refreshEngines()
    }

    // EN: Re-apply engines when devices or default output change.
    // ZH: 设备或默认输出变化时重新应用引擎。
    private func bindDeviceUpdates() {
        deviceManager.$devices
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshEngines()
            }
            .store(in: &cancellables)

        deviceManager.$defaultOutputID
            .receive(on: DispatchQueue.main)
            .sink { [weak self] _ in
                self?.refreshEngines()
            }
            .store(in: &cancellables)
    }

    // EN: Persist user settings to UserDefaults.
    // ZH: 将用户设置持久化到 UserDefaults。
    private func persistSettings() {
        guard !isInitializing else { return }
        let defaults = UserDefaults.standard
        defaults.set(isEnabled, forKey: UserDefaultsKeys.isEnabled)
        defaults.set(selectionMode.rawValue, forKey: UserDefaultsKeys.selectionMode)
        defaults.set(streamType.rawValue, forKey: UserDefaultsKeys.streamType)
        defaults.set(freqHz, forKey: UserDefaultsKeys.freqHz)
        defaults.set(amplitudePct, forKey: UserDefaultsKeys.amplitudePct)
        defaults.set(onSeconds, forKey: UserDefaultsKeys.onSeconds)
        defaults.set(offSeconds, forKey: UserDefaultsKeys.offSeconds)
        defaults.set(fadeSeconds, forKey: UserDefaultsKeys.fadeSeconds)
        defaults.set(Array(customDeviceUIDs), forKey: UserDefaultsKeys.customDeviceUIDs)
        defaults.set(launchAtLogin, forKey: UserDefaultsKeys.launchAtLogin)
        defaults.set(language.rawValue, forKey: UserDefaultsKeys.language)
    }

    // EN: Update login item state.
    // ZH: 更新开机启动状态。
    private func updateLoginItem() {
        guard !isInitializing else { return }
        loginManager.setEnabled(launchAtLogin)
    }

    // EN: Resolve active devices and start/stop audio engines.
    // ZH: 解析活跃设备并启动/停止音频引擎。
    private func refreshEngines() {
        devices = deviceManager.devices
        let active = deviceManager.resolveActiveDevices(
            mode: selectionMode,
            customUIDs: customDeviceUIDs,
            defaultOutputID: deviceManager.defaultOutputID
        )
        activeDevices = active

        let settings = AudioSettings(
            isEnabled: isEnabled,
            selectionMode: selectionMode,
            streamType: streamType,
            freqHz: freqHz,
            amplitudePct: amplitudePct,
            onSeconds: onSeconds,
            offSeconds: offSeconds,
            fadeSeconds: fadeSeconds,
            customDeviceUIDs: customDeviceUIDs
        )
        engineManager.apply(activeDevices: active, settings: settings)
        engineStatuses = engineManager.statuses(for: devices)
    }

    // EN: Shortcut for localized strings.
    // ZH: 本地化字符串快捷方法。
    func t(_ key: String) -> String {
        LocalizationData.shared.localized(key, language: language)
    }

    // EN: Localized string with format arguments.
    // ZH: 带格式参数的本地化字符串。
    func tf(_ key: String, _ args: CVarArg...) -> String {
        let format = t(key)
        return String(format: format, locale: language.locale, arguments: args)
    }
}
