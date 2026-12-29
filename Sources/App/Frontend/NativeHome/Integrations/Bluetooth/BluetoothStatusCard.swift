import HADashboardPanelsKit
import Shared
import SwiftUI

/// The card at the top of the Bluetooth dashboard (`.network-status`): a disc that says how the
/// network is, the status in words with the connection slots in use under it, and Bluetooth's
/// mark.
struct BluetoothStatusCard: View {
    let summary: BluetoothSummary
    /// While the adapters are not counted yet.
    let isLoading: Bool

    private var color: Color {
        switch summary.status {
        case .online: .haSuccessColor
        case .warning: .haWarningColor
        case .offline: .haErrorColor
        }
    }

    private var icon: MaterialDesignIcons {
        switch summary.status {
        case .online: .checkIcon
        case .warning: .alertCircleOutlineIcon
        case .offline: .closeCircleOutlineIcon
        }
    }

    private var status: String {
        switch summary.status {
        case .online: FrontendStrings.uiPanelConfigBluetoothStatusOnline
        case .warning: FrontendStrings.uiPanelConfigBluetoothStatusWarning
        case .offline: FrontendStrings.uiPanelConfigBluetoothStatusOffline
        }
    }

    var body: some View {
        HACard {
            HStack(spacing: DesignSystem.Spaces.two) {
                if isLoading {
                    ProgressView()
                        .frame(width: 40, height: 40)
                } else {
                    MaterialDesignIconsImage(icon: icon, size: 24)
                        .foregroundStyle(color)
                        .frame(width: 40, height: 40)
                        .background(color.opacity(0.2))
                        .clipShape(Circle())
                }
                VStack(alignment: .leading, spacing: 2) {
                    if !isLoading {
                        Text(status)
                            .haFont(.system(size: 16))
                    }
                    Text(FrontendStrings.format(
                        FrontendStrings.uiPanelConfigBluetoothConnectionsSummary,
                        ["used": summary.usedSlots, "total": summary.totalSlots]
                    ))
                    .haFont(.system(size: 12))
                    .foregroundStyle(.secondary)
                }
                Spacer(minLength: .zero)
                DashboardIntegrationIcon(domain: "bluetooth", size: 40)
            }
            .padding(DesignSystem.Spaces.two)
        }
    }
}

#Preview {
    BluetoothStatusCard(
        summary: BluetoothSummary(adapterCount: 2, allocations: [], states: []),
        isLoading: false
    )
    .padding()
}
