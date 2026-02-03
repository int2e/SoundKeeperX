import AppKit
import SwiftUI

// EN: Menu bar popover content.
// ZH: 菜单栏弹出内容。
struct MenuBarView: View {
    @EnvironmentObject private var appState: AppState

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Toggle(appState.t("menu.enabled"), isOn: $appState.isEnabled)

            Picker(appState.t("menu.mode"), selection: $appState.selectionMode) {
                ForEach(SelectionMode.allCases) { mode in
                    Text(appState.t(mode.titleKey)).tag(mode)
                }
            }

            Picker(appState.t("menu.stream"), selection: $appState.streamType) {
                ForEach(StreamType.allCases) { type in
                    Text(appState.t(type.titleKey)).tag(type)
                }
            }

            Toggle(appState.t("menu.launch_at_login"), isOn: $appState.launchAtLogin)

            Divider()

            Text(appState.tf("menu.active_devices", appState.activeDevices.count))
                .font(.caption)
                .foregroundStyle(.secondary)

            Button(appState.t("menu.settings")) {
                SettingsWindowController.shared.show(appState: appState)
            }
            Divider()
            Button(appState.t("menu.quit")) {
                NSApp.terminate(nil)
            }
        }
        .padding(.vertical, 6)
        .frame(minWidth: 220)
    }
}
