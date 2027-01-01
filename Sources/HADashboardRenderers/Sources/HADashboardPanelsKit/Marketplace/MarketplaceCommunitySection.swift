import HADashboardUIKit
import SwiftUI

/// Who made a repository, which is not Home Assistant, and where its code and issues are.
struct MarketplaceCommunitySection: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.locale) private var locale
    @Environment(\.openURL) private var openURL
    let repository: MarketplaceRepository

    var body: some View {
        Section {
            Text(madeBy)
                .haFont(.body)
                .haTextStyle(.primary)
                .tint(Color.haPrimary)
                .fixedSize(horizontal: false, vertical: true)
            link(strings.repositoryDetailsSourceCode, icon: .githubIcon, address: repository.gitHubAddress)
            link(strings.repositoryDetailsIssueTracker, icon: .bugIcon, address: repository.issuesAddress)
        } header: {
            MarketplaceListHeader(title: strings.repositoryCommunityTitle)
        }
    }

    /// Each author leads to their page at GitHub.
    private var madeBy: AttributedString {
        let authors = repository.personalAuthorNames
        guard !authors.isEmpty else {
            return AttributedString(strings.repositoryCommunityMadeByCommunity)
        }
        let names = authors.formatted(.list(type: .and).locale(locale))
        var text = AttributedString(strings.repositoryCommunityMadeBy(names, authors.count))
        guard var range = text.range(of: names) else {
            return text
        }
        for author in authors {
            guard let name = text[range].range(of: author) else {
                continue
            }
            text[name].link = MarketplaceRepository.gitHubAddress(ofAccount: author)
            range = name.upperBound ..< range.upperBound
        }
        return text
    }

    @ViewBuilder
    private func link(_ title: String, icon: MaterialDesignIcons, address: String) -> some View {
        if let url = URL(string: address) {
            Button {
                openURL(url)
            } label: {
                Label {
                    Text(title)
                        .haFont(.body)
                } icon: {
                    MaterialDesignIconsImage(icon: icon, size: 24)
                }
                .foregroundStyle(Color.haPrimary)
            }
            .accessibilityAddTraits(.isLink)
        }
    }
}

#Preview {
    HAInsetList {
        MarketplaceCommunitySection(repository: MarketplaceRepository(
            id: "1", name: "Tide Clock", fullName: "nora-lindqvist/tide-clock", type: .integration,
            authors: ["@nora-lindqvist", "@tomas-reyes"]
        ))
    }
}
