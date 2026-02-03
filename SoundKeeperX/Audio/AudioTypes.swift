import Foundation

// EN: Device selection modes.
// ZH: 设备选择模式。
enum SelectionMode: String, CaseIterable, Identifiable {
    case primary
    case all
    case digital
    case analog
    case custom

    var id: String { rawValue }

    // EN: Localization key for display title.
    // ZH: 显示标题的本地化键。
    var titleKey: String {
        switch self {
        case .primary: return "selection.primary"
        case .all: return "selection.all"
        case .digital: return "selection.digital"
        case .analog: return "selection.analog"
        case .custom: return "selection.custom"
        }
    }
}

// EN: Signal types used to keep audio active.
// ZH: 用于保持音频活跃的信号类型。
enum StreamType: String, CaseIterable, Identifiable {
    case openOnly
    case zero
    case fluctuate
    case sine
    case white
    case brown
    case pink

    var id: String { rawValue }

    // EN: Localization key for display title.
    // ZH: 显示标题的本地化键。
    var titleKey: String {
        switch self {
        case .openOnly: return "stream.open_only"
        case .zero: return "stream.zero"
        case .fluctuate: return "stream.fluctuate"
        case .sine: return "stream.sine"
        case .white: return "stream.white"
        case .brown: return "stream.brown"
        case .pink: return "stream.pink"
        }
    }
}

// EN: Current audio behavior settings.
// ZH: 当前音频行为设置。
struct AudioSettings: Equatable {
    var isEnabled: Bool
    var selectionMode: SelectionMode
    var streamType: StreamType
    var freqHz: Double
    var amplitudePct: Double
    var onSeconds: Double
    var offSeconds: Double
    var fadeSeconds: Double
    var customDeviceUIDs: Set<String>
}

// EN: Default settings on first launch.
// ZH: 首次启动时的默认设置。
enum Defaults {
    static let isEnabled = true
    static let selectionMode: SelectionMode = .primary
    static let streamType: StreamType = .fluctuate
    static let freqHz = 50.0
    static let amplitudePct = 1.0
    static let onSeconds = 5.0
    static let offSeconds = 10.0
    static let fadeSeconds = 0.0
    static let language: AppLanguage = .english
}

// EN: UserDefaults keys for persisted settings.
// ZH: 设置持久化的 UserDefaults 键。
enum UserDefaultsKeys {
    static let isEnabled = "isEnabled"
    static let selectionMode = "selectionMode"
    static let streamType = "streamType"
    static let freqHz = "freqHz"
    static let amplitudePct = "amplitudePct"
    static let onSeconds = "onSeconds"
    static let offSeconds = "offSeconds"
    static let fadeSeconds = "fadeSeconds"
    static let customDeviceUIDs = "customDeviceUIDs"
    static let launchAtLogin = "launchAtLogin"
    static let language = "language"
}
