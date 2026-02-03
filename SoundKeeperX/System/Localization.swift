import Foundation

// EN: Supported application languages.
// ZH: 应用支持的语言列表。
enum AppLanguage: String, CaseIterable, Identifiable {
    case english = "en"
    case simplifiedChinese = "zh-Hans"

    var id: String { rawValue }

    var localeIdentifier: String {
        switch self {
        case .english:
            return "en"
        case .simplifiedChinese:
            return "zh-Hans"
        }
    }

    // EN: Locale used for formatting numbers and strings.
    // ZH: 用于格式化数字与字符串的 Locale。
    var locale: Locale {
        Locale(identifier: localeIdentifier)
    }

    var resourceSuffix: String {
        rawValue
    }

    // EN: Localization key for the language display name.
    // ZH: 语言显示名称的本地化键。
    var titleKey: String {
        switch self {
        case .english:
            return "language.english"
        case .simplifiedChinese:
            return "language.zh_hans"
        }
    }
}

// EN: JSON-backed localization loader with in-memory cache.
// ZH: 基于 JSON 的本地化加载器，带内存缓存。
final class LocalizationData {
    static let shared = LocalizationData()

    private var cache: [AppLanguage: [String: String]] = [:]

    // EN: Returns localized string, falling back to English and then the key.
    // ZH: 返回本地化字符串，优先英文兜底，最后返回 key 本身。
    func localized(_ key: String, language: AppLanguage) -> String {
        let value = strings(for: language)[key]
        if let value { return value }
        if language != .english, let fallback = strings(for: .english)[key] {
            return fallback
        }
        return key
    }

    // EN: Load strings for the given language (cached).
    // ZH: 读取指定语言的字典（带缓存）。
    private func strings(for language: AppLanguage) -> [String: String] {
        if let cached = cache[language] { return cached }
        let loaded = loadStrings(for: language)
        cache[language] = loaded
        return loaded
    }

    // EN: Read JSON file from the app bundle.
    // ZH: 从应用 bundle 读取 JSON 文件。
    private func loadStrings(for language: AppLanguage) -> [String: String] {
        let resourceName = "localization_\(language.resourceSuffix)"
        guard let url = Bundle.main.url(forResource: resourceName, withExtension: "json") else {
            return [:]
        }
        do {
            let data = try Data(contentsOf: url)
            return try JSONDecoder().decode([String: String].self, from: data)
        } catch {
            return [:]
        }
    }
}
