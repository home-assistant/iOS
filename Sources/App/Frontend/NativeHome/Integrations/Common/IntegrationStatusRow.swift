import HADashboardPanelsKit
import SwiftUI

/// The status at the top of a panel's dashboard (the frontend's `network-status` card): a disc
/// with a check, a warning or an error, what the status is called, a line under it, and the
/// integration's mark.
struct IntegrationStatusRow: View {
    enum Level {
        case online
        case warning
        case offline
    }

    let level: Level
    let status: String
    let detail: String
    /// The integration whose brand icon closes the row; `nil` for none.
    var domain: String?

    private var color: Color {
        switch level {
        case .online: .haSuccessColor
        case .warning: .haWarningColor
        case .offline: .haErrorColor
        }
    }

    private var icon: MaterialDesignIcons {
        switch level {
        case .online: .checkIcon
        case .warning: .alertOutlineIcon
        case .offline: .alertCircleOutlineIcon
        }
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .foregroundStyle(color)
                .frame(width: 40, height: 40)
                .background(color.opacity(0.2), in: Circle())
            VStack(alignment: .leading, spacing: 2) {
                Text(status)
                    .haFont(.system(size: 20, weight: .medium))
                Text(detail)
                    .haFont(.system(size: 14))
                    .foregroundStyle(.secondary)
            }
            Spacer(minLength: DesignSystem.Spaces.one)
            if let domain {
                DashboardIntegrationIcon(domain: domain, size: 40)
            }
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
        IntegrationStatusRow(level: .warning, status: "Warning", detail: "1/2 devices online")
    }
    .padding()
}
