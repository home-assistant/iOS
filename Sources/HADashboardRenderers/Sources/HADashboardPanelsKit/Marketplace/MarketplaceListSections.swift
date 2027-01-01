import HADashboardUIKit
import SwiftUI

/// The repositories of the Browse and the Installed tab, under the headings they are grouped by.
struct MarketplaceListSections<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.editMode) private var editMode
    let sections: [MarketplaceListSection]
    let tab: MarketplaceTab
    /// How many repositories are new, of all there are.
    let newCount: Int
    let actions: MarketplaceActions<Host>

    var body: some View {
        if sections.isEmpty {
            Section {
                Text(strings.dashboardNoData)
                    .haTextStyle(.secondary)
            }
        }
        ForEach(sections) { section in
            Section {
                ForEach(section.repositories) { repository in
                    MarketplaceRepositoryListRow(
                        repository: repository,
                        actions: actions,
                        isOnInstalledTab: tab == .installed
                    )
                    .tag(repository.id)
                }
            } header: {
                if let title = strings.title(of: section.kind) {
                    MarketplaceListHeader(
                        title: title,
                        action: section.kind == .status(.new) ? strings.menuDismiss : nil
                    ) {
                        actions.dismissAllNew(count: newCount)
                    }
                }
            }
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    let repositories = MarketplaceRepository.list(from: .array(DashboardMarketplacePreviewServer.repositories))
    return HAInsetList {
        MarketplaceListSections(
            sections: MarketplaceListArrangement().sections(
                of: repositories,
                words: DashboardMarketplacePreviewFixtures.strings.listWords
            ),
            tab: .browse,
            newCount: 1,
            actions: MarketplaceActions(model: DashboardMarketplaceModel(host: host))
        )
    }
}
