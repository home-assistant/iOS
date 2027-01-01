import HADashboardUIKit
import SwiftUI

/// A nested part of what a device announced, as YAML (`dialog-ssdp-raw-data`): pushed from the
/// device's discovery information, to be read and copied.
struct DashboardDiscoveryRawDataView: View {
    let title: String
    let value: HADashboardValue

    var body: some View {
        ScrollView {
            Text(value.displayText)
                .haFont(.footnote.monospaced())
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(DesignSystem.Spaces.two)
        }
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
    }
}

#Preview {
    NavigationStack {
        DashboardDiscoveryRawDataView(
            title: "Raw data: serviceList",
            value: ["service": ["serviceType": "urn:schemas-upnp-org:service:AVTransport:1"]]
        )
    }
}
