import HADashboardUIKit
import SwiftUI

/// The mark next to a repository's name that says it is installed, or has an update.
struct MarketplaceStatusMark: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    let repository: MarketplaceRepository
    /// Whether an installed one is marked; where everything is, the mark says nothing.
    var marksInstalled = true

    var body: some View {
        if repository.isUpdateSkipped {
            mark(.arrowUpCircleOutlineIcon, Color.secondary, strings.repositoryStatusUpdateSkipped)
        } else if repository.hasUpdate {
            mark(.arrowUpCircleIcon, .haWarningColor, strings.standingUpdateAvailable)
        } else if repository.isInstalled, marksInstalled {
            mark(.checkCircleIcon, .haSuccessColor, strings.repositoryStatusInstalled)
        }
    }

    private func mark(_ icon: MaterialDesignIcons, _ color: Color, _ label: String) -> some View {
        MaterialDesignIconsImage(icon: icon, size: 18)
            .foregroundStyle(color)
            .accessibilityElement()
            .accessibilityLabel(label)
    }
}

#Preview {
    MarketplaceStatusMark(
        repository: MarketplaceRepository(id: "1", name: "A", fullName: "a/b", type: .theme, isInstalled: true)
    )
}
