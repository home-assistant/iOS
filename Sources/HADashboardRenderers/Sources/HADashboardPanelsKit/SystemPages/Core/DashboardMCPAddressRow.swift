import HADashboardUIKit
import SwiftUI

/// An address of the Model Context Protocol server (`_renderUrlRow`): what it gives access to, its
/// path, and the button that copies it whole.
struct DashboardMCPAddressRow<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    private let name: String
    private let path: String
    @State private var hasCopied = false

    init(host: Host, name: String, path: String) {
        self.host = host
        self.name = name
        self.path = path
    }

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text(name)
                Text("…\(path)")
                    .haFont(.footnote)
                    .haTextStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                Task {
                    await copy()
                }
            } label: {
                Image(systemSymbol: hasCopied ? .checkmark : .docOnDoc)
            }
            .buttonStyle(.borderless)
            .accessibilityLabel(hasCopied ? strings.copiedToClipboard : strings.mcpCopyURL)
        }
    }

    private func copy() async {
        guard let url = await host.serverURL(path) else {
            return
        }
        UIPasteboard.general.string = url.absoluteString
        hasCopied = true
        try? await Task.sleep(for: .seconds(2))
        hasCopied = false
    }
}

#Preview {
    HAInsetList {
        DashboardMCPAddressRow(
            host: DashboardSystemPagesPreviewHost(),
            name: "Assist",
            path: MCPServerAPI(id: "assist", name: "Assist").path
        )
    }
}
