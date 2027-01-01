import HADashboardUIKit
import SwiftUI

/// The developer tools' YAML tab (`tools-yaml-config`), drawn the way the app's settings are:
/// checking the configuration and restarting, and reloading the YAML of everything, of the core,
/// of the themes and of each integration that can reload it.
public struct DashboardYAMLToolPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @State private var domains: [String] = []
    @State private var check: ConfigurationCheck?
    @State private var isChecking = false
    @State private var isAskingToRestart = false

    public init(host: Host) {
        self.host = host
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    public var body: some View {
        HAInsetList {
            Section {
                Button {
                    Task {
                        await checkConfiguration()
                    }
                } label: {
                    HStack {
                        Text(strings.yamlCheckConfig)
                        if isChecking {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(isChecking)
                if let check {
                    Label(
                        check.isValid ? strings.yamlValid : strings.yamlInvalid,
                        systemSymbol: check.isValid ? .checkmarkCircleFill : .xmarkOctagonFill
                    )
                    .foregroundStyle(check.isValid ? Color.haSuccessColor : Color.haErrorColor)
                    if let errors = check.errors, !errors.isEmpty {
                        problems(strings.yamlErrors, errors)
                    }
                    if let warnings = check.warnings, !warnings.isEmpty {
                        problems(strings.yamlWarnings, warnings)
                    }
                }
                Button(strings.restartHomeAssistant, role: .destructive) {
                    isAskingToRestart = true
                }
                .confirmationDialog(
                    strings.restartConfirmTitle,
                    isPresented: $isAskingToRestart,
                    titleVisibility: .visible
                ) {
                    Button(strings.restartConfirmAction, role: .destructive) {
                        perform("homeassistant", "restart")
                    }
                    Button(panelStrings.cancelLabel, role: .cancel) {}
                } message: {
                    Text(strings.restartConfirmDescription)
                }
            } header: {
                Text(strings.yamlCheckHeading)
            } footer: {
                Text(strings.yamlCheckIntroduction)
            }
            Section {
                reloadRow(strings.yamlReloadAll, domain: "homeassistant", service: "reload_all")
                reloadRow(strings.yamlReloadCore, domain: "homeassistant", service: "reload_core_config")
                reloadRow(strings.yamlReloadNames["themes"] ?? "Themes", domain: "frontend", service: "reload_themes")
                ForEach(domains, id: \.self) { domain in
                    reloadRow(
                        strings.yamlReloadNames[domain] ?? host.context.presenter.integrationName(domain),
                        domain: domain,
                        service: "reload"
                    )
                }
            } header: {
                Text(strings.yamlReloadHeading)
            } footer: {
                Text(strings.yamlReloadIntroduction)
            }
        }
        .navigationTitle(strings.toolsYAML)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            if case let .success(value) = await host.system(.actions) {
                domains = ConfigurationCheck.reloadableDomains(in: ServerAction.actions(in: value))
                    .filter { !["homeassistant", "frontend"].contains($0) }
            }
        }
    }

    private func problems(_ title: String, _ text: String) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .haFont(.subheadline.weight(.semibold))
            Text(text)
                .haFont(.footnote.monospaced())
                .textSelection(.enabled)
        }
    }

    private func reloadRow(_ title: String, domain: String, service: String) -> some View {
        Button(title) {
            perform(domain, service)
        }
    }

    private func perform(_ domain: String, _ service: String) {
        host.context.perform(.performAction(HADashboardServiceCall(domain: domain, service: service)))
    }

    private func checkConfiguration() async {
        isChecking = true
        defer { isChecking = false }
        switch await host.system(.checkConfiguration) {
        case let .success(value):
            check = ConfigurationCheck(value: value)
        case let .failure(error):
            check = ConfigurationCheck(isValid: false, errors: error.message)
        }
    }
}

#Preview {
    NavigationStack {
        DashboardYAMLToolPage(host: DashboardPanelsPreviewHost())
    }
}
