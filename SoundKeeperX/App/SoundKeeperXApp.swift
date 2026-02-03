import SwiftUI

// EN: App entry point using a menu bar extra.
// ZH: 使用菜单栏扩展的应用入口。
@main
struct SoundKeeperXApp: App {
    @StateObject private var appState = AppState()

    var body: some Scene {
        MenuBarExtra {
            MenuBarView()
                .environmentObject(appState)
        } label: {
            Image(systemName: appState.isEnabled ? "waveform" : "waveform.slash")
        }
        .menuBarExtraStyle(.menu)
    }
}
