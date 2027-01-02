import HADashboardUIKit
import SwiftUI

/// A repository in a list: leads to its page, with its menu at the end. While the list is being
/// selected from it is only what is selected.
struct MarketplaceRepositoryListRow<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.editMode) private var editMode
    let repository: MarketplaceRepository
    let actions: MarketplaceActions<Host>
    var isOnInstalledTab = false

    var body: some View {
        if editMode?.wrappedValue.isEditing == true {
            row
        } else {
            HStack(spacing: DesignSystem.Spaces.one) {
                Button {
                    actions.open(.repository(id: repository.id))
                } label: {
                    row.contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                Menu {
                    MarketplaceRepositoryMenuItems(repository: repository, actions: actions)
                } label: {
                    Image(systemSymbol: .ellipsisCircle)
                        .font(.title3)
                        .foregroundStyle(Color.haPrimary)
                        .frame(width: 44, height: 44)
                        .contentShape(Rectangle())
                        .accessibilityLabel("\(strings.menu) \(repository.name)")
                }
            }
        }
    }

    private var row: some View {
        MarketplaceRepositoryRow(
            repository: repository,
            marksInstalled: !isOnInstalledTab,
            showsVersion: isOnInstalledTab
        )
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return HAInsetList {
        MarketplaceRepositoryListRow(
            repository: MarketplaceRepository(id: "1", name: "Tide Clock", fullName: "a/b", type: .integration),
            actions: MarketplaceActions(model: DashboardMarketplaceModel(host: host))
        )
    }
}
