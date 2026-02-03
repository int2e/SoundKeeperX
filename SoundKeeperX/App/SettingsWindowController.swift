import AppKit
import SwiftUI

// EN: Manages the Settings window lifecycle.
// ZH: 管理设置窗口的生命周期。
final class SettingsWindowController {
    static let shared = SettingsWindowController()
    private var window: NSWindow?

    func show(appState: AppState) {
        let rootView = SettingsView().environmentObject(appState)
        if let window {
            window.contentView = NSHostingView(rootView: rootView)
            window.makeKeyAndOrderFront(nil)
        } else {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 620, height: 760),
                styleMask: [.titled, .closable, .miniaturizable, .resizable],
                backing: .buffered,
                defer: false
            )
            window.title = appState.t("settings.title")
            window.center()
            window.isReleasedWhenClosed = false
            window.contentView = NSHostingView(rootView: rootView)
            self.window = window
            window.makeKeyAndOrderFront(nil)
        }
        window?.title = appState.t("settings.title")
        NSApp.activate(ignoringOtherApps: true)
    }

    func updateTitle(appState: AppState) {
        window?.title = appState.t("settings.title")
    }
}
