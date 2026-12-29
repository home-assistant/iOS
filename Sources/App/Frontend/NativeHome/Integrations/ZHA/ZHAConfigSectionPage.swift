import HADashboardPanelsKit
import Shared
import SwiftUI

/// A section of the Zigbee integration's configuration other than the options
/// (`zha-config-section-page`): the form the server describes for it, its fields named by the
/// server's translations (`component.zha.config_panel.<section>.<field>`), and the button that
/// saves the whole configuration.
struct ZHAConfigSectionPage<Host: DashboardIntegrationsHost>: View {
    @ObservedObject private var host: Host
    private let sectionId: String
    @State private var state = DashboardSystemLoadState<ZHAConfiguration>.loading
    @State private var data: [String: HADashboardValue] = [:]
    /// What the server calls the section and its settings.
    @State private var words: [String: String] = [:]
    @State private var saveState = HAProgressButtonState.idle

    init(host: Host, sectionId: String) {
        self.host = host
        self.sectionId = sectionId
    }

    private func word(_ key: String) -> String? {
        words["component.zha.config_panel.\(sectionId).\(key)"]
    }

    var body: some View {
        Group {
            switch state {
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message))
            case let .loaded(configuration):
                if let schema = configuration.schemas[sectionId] {
                    IntegrationPageScroll {
                        DashboardFormView(
                            fields: HADashboardFormField.fields(.array(schema)),
                            data: $data,
                            label: { field, _ in word(field.name) ?? field.name }
                        )
                    }
                    .dashboardBottomButtons {
                        HAProgressButton(
                            FrontendStrings.uiPanelConfigZhaConfigurationPageUpdateButton,
                            state: saveState
                        ) {
                            Task {
                                await save(configuration)
                            }
                        }
                        .disabled(saveState == .inProgress)
                        .frame(maxWidth: .infinity)
                    }
                } else {
                    HAEmptyStateView(icon: .tuneIcon, description: L10n.NativeHome.Integrations.Common.failedToLoad) {}
                }
            }
        }
        .navigationTitle(word("title") ?? sectionId)
        .navigationBarTitleDisplayMode(.inline)
        .environmentObject(host.context)
        .task {
            words = await host.panelWords(of: "zha")
            switch await host.integrations(.zha(.configuration)) {
            case let .success(value):
                let configuration = ZHAConfiguration(value: value)
                data = configuration.data[sectionId] ?? [:]
                state = .loaded(configuration)
            case let .failure(failure):
                state = .failed(failure.message)
            }
        }
    }

    private func save(_ configuration: ZHAConfiguration) async {
        var changed = configuration
        changed.data[sectionId] = data
        saveState = .inProgress
        switch await host.integrations(.zha(.updateConfiguration(changed.dataValue))) {
        case .success:
            state = .loaded(changed)
            saveState = .success
        case .failure:
            saveState = .failure
        }
        try? await Task.sleep(for: .seconds(2))
        saveState = .idle
    }
}

#Preview {
    NavigationStack {
        ZHAConfigSectionPage(host: DashboardIntegrationsPreviewFixtures.host(), sectionId: "zha_alarm_options")
    }
}
