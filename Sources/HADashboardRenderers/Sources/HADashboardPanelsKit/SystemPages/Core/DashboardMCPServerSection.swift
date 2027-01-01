import HADashboardUIKit
import SwiftUI

/// The Model Context Protocol server on the AI page (`mcp-pref`): what it is for with the way to
/// its documentation, the button that sets it up and, once it is, the addresses an AI app is given
/// with a button to copy each. Only the path is shown, so screenshots do not reveal the server.
struct DashboardMCPServerSection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @ObservedObject private var model: DashboardMCPServerModel

    init(host: Host, model: DashboardMCPServerModel) {
        self.host = host
        self.model = model
    }

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    var body: some View {
        Section {
            header
            switch model.state {
            case .loading:
                ProgressView()
                    .frame(maxWidth: .infinity)
            case let .failed(message):
                HAAlertView(title: strings.mcpLoadError, alertType: .error) {
                    if let message {
                        Text(message)
                    }
                }
                .listRowInsets(EdgeInsets())
            case .loaded:
                if model.enabledEntry != nil {
                    DashboardMCPAddressRow(host: host, name: strings.mcpMainURL, path: MCPServerAPI.mainPath)
                    Button(strings.mcpConfigure) {
                        model.configure()
                    }
                } else {
                    Button(strings.mcpEnable) {
                        Task {
                            await model.enable(strings: strings)
                        }
                    }
                    .disabled(model.isEnabling)
                }
            }
        }
        if model.enabledEntry != nil {
            if !model.apis.isEmpty {
                Section(strings.mcpIndividualURLs) {
                    ForEach(model.apis) { api in
                        DashboardMCPAddressRow(host: host, name: api.name, path: api.path)
                    }
                }
            }
            Section {
                Button(strings.mcpDisable, role: .destructive) {
                    model.isAskingToDisable = true
                }
            }
        }
    }

    private var header: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(strings.mcpTitle)
                Text(description)
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
            }
        } icon: {
            DashboardIntegrationIcon(domain: MCPServerAPI.domain)
        }
    }

    /// The sentence with its link to the documentation of the server's version.
    private var description: AttributedString {
        let address = DocumentationAddress.url(version: model.version, path: "/integrations/mcp_server/")
        let sentence = model.enabledEntry == nil ? strings.mcpDescriptionDisabled : strings.mcpDescription
        var link = AttributedString(strings.mcpDocumentation)
        link.link = URL(string: address)
        var text = AttributedString(sentence(strings.mcpDocumentation))
        if let range = text.range(of: strings.mcpDocumentation) {
            text.replaceSubrange(range, with: link)
        }
        return text
    }
}

#Preview {
    let host = DashboardSystemPagesPreviewHost()
    HAInsetList {
        DashboardMCPServerSection(host: host, model: DashboardMCPServerModel(host: host))
    }
}
