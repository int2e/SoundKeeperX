import CoreAudio
import Foundation

// EN: Structured error with localization key and optional detail.
// ZH: 带本地化键与可选详情的结构化错误。
struct EngineError: Equatable {
    let key: String
    let detail: String?
}

// EN: Per-device engine status for diagnostics.
// ZH: 诊断用的设备引擎状态。
struct EngineStatus: Identifiable {
    let id: AudioObjectID
    let name: String
    let isRunning: Bool
    let lastError: EngineError?

    // EN: Localized status text for UI display.
    // ZH: UI 显示用的本地化状态文本。
    func statusText(language: AppLanguage) -> String {
        if isRunning {
            return LocalizationData.shared.localized("status.running", language: language)
        }
        if let lastError {
            let base = LocalizationData.shared.localized(lastError.key, language: language)
            let message: String
            if let detail = lastError.detail, !detail.isEmpty {
                let detailFormat = LocalizationData.shared.localized("error.detail_format", language: language)
                message = String(format: detailFormat, locale: language.locale, arguments: [base, detail])
            } else {
                message = base
            }
            let format = LocalizationData.shared.localized("status.error_format", language: language)
            return String(format: format, locale: language.locale, arguments: [message])
        }
        return LocalizationData.shared.localized("status.stopped", language: language)
    }
}

// EN: Creates and manages audio engines per device.
// ZH: 为每个设备创建并管理音频引擎。
final class AudioEngineManager {
    private var engines: [AudioObjectID: DeviceAudioEngine] = [:]
    private var lastSettings: AudioSettings?

    // EN: Apply settings to active devices, restarting if settings changed.
    // ZH: 将设置应用到活跃设备，如设置变化则重启引擎。
    func apply(activeDevices: [AudioDevice], settings: AudioSettings) {
        if !settings.isEnabled {
            stopAll()
            lastSettings = settings
            return
        }

        let settingsChanged = lastSettings != settings
        if settingsChanged {
            stopAll()
        }

        let activeIDs = Set(activeDevices.map { $0.id })

        for device in activeDevices {
            if engines[device.id] == nil {
                let engine = DeviceAudioEngine(device: device, settings: settings)
                _ = engine.start()
                engines[device.id] = engine
            }
        }

        for (id, engine) in engines {
            if !activeIDs.contains(id) {
                engine.stop()
                engines[id] = nil
            }
        }

        lastSettings = settings
    }

    // EN: Stop and dispose all engines.
    // ZH: 停止并销毁所有引擎。
    func stopAll() {
        for (_, engine) in engines {
            engine.stop()
        }
        engines.removeAll()
    }

    // EN: Map active engines to human-readable status list.
    // ZH: 将活跃引擎映射为可显示的状态列表。
    func statuses(for devices: [AudioDevice]) -> [EngineStatus] {
        let deviceMap = Dictionary(uniqueKeysWithValues: devices.map { ($0.id, $0.name) })
        return engines.values.map { engine in
            EngineStatus(
                id: engine.device.id,
                name: deviceMap[engine.device.id] ?? engine.device.name,
                isRunning: engine.isRunning,
                lastError: engine.lastError
            )
        }.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
}
