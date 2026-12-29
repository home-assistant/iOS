import HADashboardPanelsKit
import SwiftUI

/// The network's status at the top of the Z-Wave dashboard (`_renderNetworkStatus`): a disc with a
/// check or a warning, "Online" or "Offline", how many devices there are, and the integration's
/// mark.
struct ZWaveJSNetworkStatusRow: View {
    let isOnline: Bool
    let status: String
    let detail: String

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            MaterialDesignIconsImage(icon: isOnline ? .checkIcon : .alertCircleOutlineIcon, size: 24)
                .foregroundStyle(isOnline ? Color.haSuccessColor : Color.haErrorColor)
                .frame(width: 40, height: 40)
                .background((isOnline ? Color.haSuccessColor : Color.haErrorColor).opacity(0.2), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(status)
                    .haFont(.system(size: 20, weight: .medium))
                Text(detail)
                    .haFont(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            DashboardIntegrationIcon(domain: "zwave_js", size: 40)
        }
        .padding(DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity, alignment: .leading)
        .haThemedText()
        .background(Color.haCardBackground)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HAGroupedList {
        ZWaveJSNetworkStatusRow(isOnline: true, status: "Online", detail: "6 devices (1 offline)")
    }
    .padding()
}
