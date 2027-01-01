import HADashboardUIKit
import SwiftUI

/// A service's discovery information in the Zeroconf browser (`dialog-zeroconf-discovery-info`),
/// in a sheet's stack: its name, type and port, its IP addresses and its properties. The bar
/// copies the whole of it to the clipboard as JSON.
struct DashboardZeroconfDiscoveryView: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    let service: ZeroconfDiscovery

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    var body: some View {
        HAInsetList {
            Section {
                LabeledContent(strings.zeroconfName, value: service.name)
                LabeledContent(strings.zeroconfType, value: service.type)
                LabeledContent(strings.zeroconfPort, value: service.port.map(String.init) ?? "")
            }
            Section(strings.zeroconfIPAddresses) {
                ForEach(service.ipAddresses, id: \.self) { address in
                    Text(address)
                }
            }
            Section(strings.zeroconfProperties) {
                ForEach(service.properties.keys.sorted(), id: \.self) { name in
                    LabeledContent(name, value: service.properties[name]?.displayText ?? "")
                }
            }
        }
        .textSelection(.enabled)
        .navigationTitle(strings.zeroconfDiscoveryInformation)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton {
                    dismiss()
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    UIPasteboard.general.string = ToolsJSON.string(service.value)
                } label: {
                    Label(strings.zeroconfCopyToClipboard, systemSymbol: .docOnDoc)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        if let service = SystemPagesToolsFixtures.zeroconfServices.first.flatMap(ZeroconfDiscovery.init(value:)) {
            DashboardZeroconfDiscoveryView(service: service)
        }
    }
}
