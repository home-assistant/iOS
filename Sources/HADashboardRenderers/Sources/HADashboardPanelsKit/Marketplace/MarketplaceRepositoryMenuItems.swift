import HADashboardUIKit
import SFSafeSymbols
import SwiftUI

/// What the menu of a repository offers, in a list and on its page
/// (`ha-marketplace-repository-overflow-menu`).
struct MarketplaceRepositoryMenuItems<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.openURL) private var openURL
    let repository: MarketplaceRepository
    let actions: MarketplaceActions<Host>
    /// Whether its pre-releases count, and what changes that; only its page knows.
    var preReleases: Binding<Bool>?

    private var isShown: Bool { actions.shownRepositoryId == repository.id }

    var body: some View {
        Section {
            if !isShown {
                button(strings.commonShow, .infoCircle) {
                    actions.open(.repository(id: repository.id))
                }
            }
            if let address = URL(string: repository.gitHubAddress) {
                button(strings.commonRepository, .link) { openURL(address) }
            }
            button(strings.repositoryMenuUpdateInformation, .arrowDownCircle) {
                Task { await actions.refresh(repository) }
            }
            let isInstalled = !repository.installedVersion.isEmpty
            button(
                isInstalled ? strings.repositoryMenuReinstall : strings.commonInstall,
                isInstalled ? .arrowClockwise : .squareAndArrowDown
            ) {
                actions.install(repository, reinstalls: isInstalled)
            }
            button(strings.repositoryMenuInstallOtherVersion, .clockArrowCirclepath) {
                actions.install(repository, choosesVersion: true)
            }
            if let preReleases {
                let isIncluded = preReleases.wrappedValue
                button(
                    isIncluded ? strings.repositoryMenuExcludePreReleases : strings.repositoryMenuIncludePreReleases,
                    isIncluded ? .xmarkCircle : .testtube2
                ) {
                    preReleases.wrappedValue = !isIncluded
                }
            }
            if repository.isNew {
                button(strings.repositoryMenuDismissNew, .checkmarkCircle) {
                    Task { await actions.dismissNew(repository) }
                }
            }
        }
        Section {
            if let address = URL(string: repository.issuesAddress) {
                button(strings.repositoryMenuIssueTracker, .ladybug) { openURL(address) }
            }
            if !repository.installedVersion.isEmpty {
                button(strings.commonUninstall, .trash, role: .destructive) {
                    Task { await actions.uninstall(repository) }
                }
            }
        }
    }

    private func button(
        _ title: String,
        _ symbol: SFSymbol,
        role: ButtonRole? = nil,
        action: @escaping () -> Void
    ) -> some View {
        Button(role: role, action: action) {
            Label(title, systemSymbol: symbol)
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return Menu {
        MarketplaceRepositoryMenuItems(
            repository: MarketplaceRepository(id: "1", name: "Tide Clock", fullName: "a/b", type: .integration),
            actions: MarketplaceActions(model: DashboardMarketplaceModel(host: host))
        )
    } label: {
        Text(verbatim: "Menu")
    }
}
