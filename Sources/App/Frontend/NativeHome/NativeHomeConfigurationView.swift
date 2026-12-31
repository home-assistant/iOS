import Shared
import SwiftUI

/// The configuration of the Native Home experiment: the alternatives being tried for parts of the
/// native dashboards, for whoever has the experiment on to compare.
struct NativeHomeConfigurationView: View {
    @ObservedObject private var configuration: NativeHomeConfiguration

    init(configuration: NativeHomeConfiguration = .shared) {
        self.configuration = configuration
    }

    var body: some View {
        List {
            Section {
                Picker(L10n.NativeHome.Configuration.ViewPicker.header, selection: $configuration.viewPickerStyle) {
                    ForEach(NativeHomeViewPickerStyle.allCases) { style in
                        Text(style.title).tag(style)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } header: {
                Text(L10n.NativeHome.Configuration.ViewPicker.header)
            } footer: {
                Text(L10n.NativeHome.Configuration.ViewPicker.footer)
            }
            Section {
                Toggle(L10n.NativeHome.Configuration.ViewSwipe.title, isOn: $configuration.swipesBetweenViews)
            } footer: {
                Text(L10n.NativeHome.Configuration.ViewSwipe.footer)
            }
            Section {
                Picker(
                    L10n.NativeHome.Configuration.Disconnected.header,
                    selection: $configuration.disconnectedStyle
                ) {
                    ForEach(NativeHomeDisconnectedStyle.allCases) { style in
                        Text(style.title).tag(style)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } header: {
                Text(L10n.NativeHome.Configuration.Disconnected.header)
            } footer: {
                Text(L10n.NativeHome.Configuration.Disconnected.footer)
            }
            Section {
                Picker(
                    FrontendStrings.uiPanelConfigAutomationPickerHeader,
                    selection: $configuration.automationEditorStyle
                ) {
                    ForEach(NativeHomeAutomationEditorStyle.allCases) { style in
                        Text(style.title).tag(style)
                    }
                }
                .pickerStyle(.inline)
                .labelsHidden()
            } header: {
                Text(FrontendStrings.uiPanelConfigAutomationPickerHeader)
            } footer: {
                Text(L10n.NativeHome.Configuration.AutomationEditor.footer)
            }
            Section {
                Toggle(
                    L10n.NativeHome.Configuration.PlatformComponents.title,
                    isOn: $configuration.usesPlatformComponents
                )
            } footer: {
                Text(L10n.NativeHome.Configuration.PlatformComponents.footer)
            }
        }
        .navigationTitle(L10n.Settings.AppLabs.NativeHome.title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        NativeHomeConfigurationView(
            configuration: NativeHomeConfiguration(
                defaults: UserDefaults(suiteName: "preview") ??
                    .standard
            )
        )
    }
}
