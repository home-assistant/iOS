import HADashboardUIKit
import HAEntityDisplayKit
import SwiftUI

/// What is known about how a repository is doing: what it needs, when it last changed, how many
/// use it and what is open (`_renderDetails`).
struct MarketplaceSignalsSection: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    let details: MarketplaceRepositoryDetails

    private var repository: MarketplaceRepository { details.repository }

    var body: some View {
        Section {
            if let version = repository.requiredVersion {
                row(.homeAssistantIcon, strings.repositoryDetailsRequires(version))
            }
            if details.includesPreReleases {
                row(.testTubeIcon, strings.repositoryDetailsPreReleasesIncluded)
            }
            if let date = repository.lastUpdated {
                row(.updateIcon, strings.repositoryCommunityLastChange(
                    HARelativeTime.text(for: date, relativeTo: now ?? Date(), locale: locale)
                ))
            }
            if repository.downloads > 0 {
                row(.downloadIcon, strings.repositoryCommunityDownloads(
                    repository.downloads,
                    formatted(repository.downloads)
                ))
            }
            row(.starIcon, strings.repositoryCommunityStars(repository.stars, formatted(repository.stars)))
            if details.openIssues > 0 {
                row(.alertCircleOutlineIcon, strings.repositoryCommunityOpenIssuesAndPrs(
                    details.openIssues,
                    formatted(details.openIssues)
                ))
            } else {
                row(.checkCircleOutlineIcon, strings.repositoryCommunityNoOpenIssuesAndPrs)
            }
        }
    }

    private func formatted(_ number: Int) -> String {
        number.formatted(.number.locale(locale))
    }

    private func row(_ icon: MaterialDesignIcons, _ text: String) -> some View {
        Label {
            Text(text)
                .haFont(.body)
                .haTextStyle(.primary)
                .fixedSize(horizontal: false, vertical: true)
        } icon: {
            MaterialDesignIconsImage(icon: icon, size: 24)
                .haTextStyle(.secondary)
                .accessibilityHidden(true)
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    HAInsetList {
        MarketplaceSignalsSection(details: MarketplaceRepositoryDetails(
            repository: MarketplaceRepository(
                id: "1", name: "Tide Clock", fullName: "a/b", type: .integration, requiredVersion: "2026.10.0",
                downloads: 18420, stars: 312, lastUpdated: Date(timeIntervalSinceNow: -86400 * 3)
            ),
            includesPreReleases: true,
            openIssues: 4
        ))
    }
}
