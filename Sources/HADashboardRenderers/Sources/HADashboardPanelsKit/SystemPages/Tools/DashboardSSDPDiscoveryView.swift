import HADashboardUIKit
import SwiftUI

/// A device's discovery information in the SSDP browser (`dialog-ssdp-discovery-info`), in a
/// sheet's stack: its name, search target and description address, its SSDP headers, and its
/// UPnP description, a nested part of which pushes its raw data (`dialog-ssdp-raw-data`). The
/// bar copies the whole of it to the clipboard as JSON.
struct DashboardSSDPDiscoveryView: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dismiss) private var dismiss
    let device: SSDPDiscovery

    private var strings: SystemPagesToolsStrings {
        pagesStrings.tools
    }

    var body: some View {
        HAInsetList {
            Section {
                LabeledContent(strings.ssdpName, value: device.name)
                LabeledContent(strings.ssdpSearchTarget, value: device.searchTarget)
                LabeledContent(strings.ssdpLocation, value: device.location ?? "")
            }
            Section(strings.ssdpHeaders) {
                ForEach(device.headers.keys.sorted(), id: \.self) { name in
                    LabeledContent(name, value: device.headers[name]?.displayText ?? "")
                }
            }
            Section(strings.ssdpUPnP) {
                ForEach(device.upnp.keys.sorted(), id: \.self) { name in
                    if let value = device.upnp[name], value.objectValue != nil || value.arrayValue != nil {
                        NavigationLink {
                            DashboardDiscoveryRawDataView(title: strings.ssdpRawDataTitle(name), value: value)
                        } label: {
                            LabeledContent(name, value: strings.ssdpShowRawData)
                        }
                    } else {
                        LabeledContent(name, value: device.upnp[name]?.displayText ?? "")
                    }
                }
            }
        }
        .textSelection(.enabled)
        .navigationTitle(strings.ssdpDiscoveryInformation)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                CloseButton {
                    dismiss()
                }
            }
            ToolbarItem(placement: .primaryAction) {
                Button {
                    UIPasteboard.general.string = ToolsJSON.string(device.value)
                } label: {
                    Label(strings.ssdpCopyToClipboard, systemSymbol: .docOnDoc)
                }
            }
        }
    }
}

#Preview {
    NavigationStack {
        if let device = SystemPagesToolsFixtures.ssdpDevices.first.flatMap(SSDPDiscovery.init(value:)) {
            DashboardSSDPDiscoveryView(device: device)
        }
    }
}
