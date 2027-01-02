import HADashboardPanelsKit
import SwiftUI

/// What a panel's dashboard says at its top: a disc with a check, a warning or an error, what the
/// status is called, a line under it, and the integration's or the page's mark. ``IntegrationStatusRow``
/// draws it on a card of its own; in a list of the system's it is a row.
struct IntegrationStatusLabel: View {
    let level: IntegrationStatusRow.Level
    let status: String
    let detail: String
    /// The integration whose brand icon closes the row; `nil` for none.
    var domain: String?
    /// The icon that closes the row of a page that is no integration's.
    var mark: MaterialDesignIcons?

    private enum Constants {
        static let iconSize: CGFloat = 24
        static let markSize: CGFloat = 40
    }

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
            MaterialDesignIconsImage(icon: icon, size: Constants.iconSize)
                .foregroundStyle(color)
                .frame(width: Constants.markSize, height: Constants.markSize)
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
                DashboardIntegrationIcon(domain: domain, size: Constants.markSize)
            } else if let mark {
                MaterialDesignIconsImage(icon: mark, size: Constants.markSize)
                    .foregroundStyle(.secondary)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HAInsetList {
        IntegrationStatusLabel(
            level: .warning,
            status: "Ports disconnected",
            detail: "2/5 connected ports in use",
            mark: .cableDataIcon
        )
    }
}
