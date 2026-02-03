import SwiftUI

// EN: Settings UI with grouped sections and inline descriptions.
// ZH: 含分组与说明文字的设置界面。
struct SettingsView: View {
    @EnvironmentObject private var appState: AppState

    // EN: Formatters to constrain numeric input.
    // ZH: 约束数值输入的格式化器。
    private let freqFormatter = NumberFormatter.decimal(min: 0, max: 20000, fractionDigits: 2)
    private let amplitudeFormatter = NumberFormatter.decimal(min: 0, max: 100, fractionDigits: 2)
    private let secondsFormatter = NumberFormatter.decimal(min: 0, max: 3600, fractionDigits: 2)

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                SettingsSection(title: appState.t("settings.general")) {
                    SettingRow(
                        title: appState.t("settings.enabled"),
                        description: appState.t("desc.enabled"),
                        labelWidth: 140
                    ) {
                        Toggle("", isOn: $appState.isEnabled)
                            .labelsHidden()
                            .accessibilityLabel(appState.t("settings.enabled"))
                    }

                    SettingRow(
                        title: appState.t("settings.launch_at_login"),
                        description: appState.t("desc.launch_at_login"),
                        labelWidth: 140
                    ) {
                        Toggle("", isOn: $appState.launchAtLogin)
                            .labelsHidden()
                            .accessibilityLabel(appState.t("settings.launch_at_login"))
                    }

                    SettingRow(
                        title: appState.t("settings.language"),
                        description: appState.t("desc.language"),
                        labelWidth: 140
                    ) {
                        Picker("", selection: $appState.language) {
                            ForEach(AppLanguage.allCases) { language in
                                Text(appState.t(language.titleKey)).tag(language)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .frame(width: 220, alignment: .leading)
                        .accessibilityLabel(appState.t("settings.language"))
                    }
                }

                SettingsSection(title: appState.t("settings.selection")) {
                    SettingRow(
                        title: appState.t("settings.mode"),
                        description: appState.t("desc.mode"),
                        labelWidth: 140
                    ) {
                        Picker("", selection: $appState.selectionMode) {
                            ForEach(SelectionMode.allCases, id: \.id) { mode in
                                Text(appState.t(mode.titleKey)).tag(mode)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .frame(width: 220, alignment: .leading)
                        .accessibilityLabel(appState.t("settings.mode"))
                    }

                    if appState.selectionMode == .custom {
                        if appState.devices.isEmpty {
                            Text(appState.t("settings.no_output_devices"))
                                .foregroundStyle(.secondary)
                                .font(.footnote)
                        } else {
                            VStack(alignment: .leading, spacing: 10) {
                                Text(appState.t("desc.custom_devices"))
                                    .foregroundStyle(.secondary)
                                    .font(.footnote)

                                ForEach(appState.devices.filter { $0.isOutput }, id: \.id) { device in
                                    VStack(alignment: .leading, spacing: 4) {
                                        Toggle(isOn: binding(for: device.uid)) {
                                            HStack {
                                                Text(device.name)
                                                Spacer()
                                                Text(device.isDigital ? appState.t("device.digital") : appState.t("device.analog"))
                                                    .foregroundStyle(.secondary)
                                                    .font(.caption)
                                            }
                                        }
                                        Text(appState.t("desc.custom_device_item"))
                                            .foregroundStyle(.secondary)
                                            .font(.footnote)
                                            .padding(.leading, 22)
                                    }
                                }
                            }
                        }
                    }
                }

                SettingsSection(title: appState.t("settings.stream")) {
                    let streamType = appState.streamType
                    let supportsFrequency = streamType == .sine || streamType == .fluctuate
                    let supportsFluctuateTiming = streamType == .fluctuate

                    SettingRow(
                        title: appState.t("settings.stream_type"),
                        description: appState.t("desc.stream_type"),
                        labelWidth: 140
                    ) {
                        Picker("", selection: $appState.streamType) {
                            ForEach(StreamType.allCases, id: \.id) { type in
                                Text(appState.t(type.titleKey)).tag(type)
                            }
                        }
                        .labelsHidden()
                        .pickerStyle(.menu)
                        .frame(width: 220, alignment: .leading)
                        .accessibilityLabel(appState.t("settings.stream_type"))
                    }

                    SettingRow(
                        title: appState.t("settings.frequency"),
                        description: appState.t("desc.frequency"),
                        labelWidth: 140
                    ) {
                        TextField("", value: $appState.freqHz, formatter: freqFormatter)
                            .frame(width: 120)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityLabel(appState.t("settings.frequency"))
                    }
                    .disabled(!supportsFrequency)

                    SettingRow(
                        title: appState.t("settings.amplitude"),
                        description: appState.t("desc.amplitude"),
                        labelWidth: 140
                    ) {
                        TextField("", value: $appState.amplitudePct, formatter: amplitudeFormatter)
                            .frame(width: 120)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityLabel(appState.t("settings.amplitude"))
                    }

                    SettingRow(
                        title: appState.t("settings.on_seconds"),
                        description: appState.t("desc.on_seconds"),
                        labelWidth: 140
                    ) {
                        TextField("", value: $appState.onSeconds, formatter: secondsFormatter)
                            .frame(width: 120)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityLabel(appState.t("settings.on_seconds"))
                    }
                    .disabled(!supportsFluctuateTiming)

                    SettingRow(
                        title: appState.t("settings.off_seconds"),
                        description: appState.t("desc.off_seconds"),
                        labelWidth: 140
                    ) {
                        TextField("", value: $appState.offSeconds, formatter: secondsFormatter)
                            .frame(width: 120)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityLabel(appState.t("settings.off_seconds"))
                    }
                    .disabled(!supportsFluctuateTiming)

                    SettingRow(
                        title: appState.t("settings.fade_seconds"),
                        description: appState.t("desc.fade_seconds"),
                        labelWidth: 140
                    ) {
                        TextField("", value: $appState.fadeSeconds, formatter: secondsFormatter)
                            .frame(width: 120)
                            .textFieldStyle(.roundedBorder)
                            .accessibilityLabel(appState.t("settings.fade_seconds"))
                    }
                    .disabled(!supportsFluctuateTiming)
                }

                SettingsSection(title: appState.t("settings.diagnostics")) {
                    Text(appState.t("desc.diagnostics"))
                        .foregroundStyle(.secondary)
                        .font(.footnote)
                    DiagnosticsView(statuses: appState.engineStatuses, language: appState.language)
                }
            }
            .padding(20)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(minWidth: 620, minHeight: 720)
        .onChange(of: appState.language) { _, _ in
            SettingsWindowController.shared.updateTitle(appState: appState)
        }
    }

    private func binding(for uid: String) -> Binding<Bool> {
        Binding(
            get: { appState.customDeviceUIDs.contains(uid) },
            set: { isSelected in
                if isSelected {
                    appState.customDeviceUIDs.insert(uid)
                } else {
                    appState.customDeviceUIDs.remove(uid)
                }
            }
        )
    }
}

private struct DiagnosticsView: View {
    let statuses: [EngineStatus]
    let language: AppLanguage

    // EN: Diagnostics list for active engines.
    // ZH: 活跃引擎的诊断列表。
    var body: some View {
        if statuses.isEmpty {
            Text(LocalizationData.shared.localized("diagnostics.no_active_engines", language: language))
                .foregroundStyle(.secondary)
        } else {
            ForEach(statuses, id: \EngineStatus.id) { (status: EngineStatus) in
                HStack {
                    Text(status.name)
                    Spacer()
                    Text(status.statusText(language: language))
                        .foregroundColor(status.isRunning ? .secondary : .red)
                        .font(.caption)
                }
            }
        }
    }
}

// EN: Visual grouping container for settings.
// ZH: 设置分组容器。
private struct SettingsSection<Content: View>: View {
    let title: String
    @ViewBuilder let content: Content

    var body: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                content
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        } label: {
            Text(title)
                .font(.headline)
        }
    }
}

// EN: Labeled row with a description line underneath.
// ZH: 带说明文字的设置行。
private struct SettingRow<Content: View>: View {
    let title: String
    let description: String
    let labelWidth: CGFloat
    @ViewBuilder let content: Content

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack(alignment: .firstTextBaseline, spacing: 12) {
                Text(title)
                    .frame(width: labelWidth, alignment: .leading)
                content
            }
            Text(description)
                .font(.footnote)
                .foregroundStyle(.secondary)
                .padding(.leading, labelWidth + 12)
        }
    }
}

private extension NumberFormatter {
    static func decimal(min: Double, max: Double, fractionDigits: Int) -> NumberFormatter {
        let formatter = NumberFormatter()
        formatter.numberStyle = .decimal
        formatter.minimum = NSNumber(value: min)
        formatter.maximum = NSNumber(value: max)
        formatter.maximumFractionDigits = fractionDigits
        formatter.minimumFractionDigits = 0
        formatter.generatesDecimalNumbers = true
        return formatter
    }
}
