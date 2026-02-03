import Foundation
import ServiceManagement

// EN: Wrapper for enabling/disabling login item.
// ZH: 管理开机启动的封装。
final class LoginItemManager {
    var isEnabled: Bool {
        SMAppService.mainApp.status == .enabled
    }

    func setEnabled(_ enabled: Bool) {
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            // Ignore failures; UI will display toggle state from stored value.
        }
    }
}
