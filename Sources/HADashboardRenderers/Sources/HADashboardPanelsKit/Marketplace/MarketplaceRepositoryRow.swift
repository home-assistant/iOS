import HADashboardUIKit
import SwiftUI

/// What a list tells of a repository: its icon and name, whether it is installed, what it is, and
/// how many use it.
struct MarketplaceRepositoryRow: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.locale) private var locale
    let repository: MarketplaceRepository
    var marksInstalled = true
    /// Whether the installed version is told instead of how many use it.
    var showsVersion = false

    var body: some View {
        HStack(alignment: .top, spacing: DesignSystem.Spaces.oneAndHalf) {
            MarketplaceRepositoryIconView(repository: repository)
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
                HStack(spacing: DesignSystem.Spaces.half) {
                    Text(repository.name)
                        .haFont(.body.weight(.medium))
                        .haTextStyle(.primary)
                    MarketplaceStatusMark(repository: repository, marksInstalled: marksInstalled)
                }
                if !repository.summary.isEmpty {
                    Text(repository.summary)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                        .lineLimit(2)
                }
                ViewThatFits(in: .horizontal) {
                    HStack(spacing: DesignSystem.Spaces.one) { facts }
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) { facts }
                }
                .haFont(.footnote)
                .haTextStyle(.secondary)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .multilineTextAlignment(.leading)
        .accessibilityElement(children: .combine)
    }

    @ViewBuilder
    private var facts: some View {
        HALabel(strings.name(of: repository.type), dense: true)
        if showsVersion {
            Text(version)
                .fixedSize(horizontal: false, vertical: true)
        } else {
            count(repository.stars, .starIcon, strings.columnStars)
            if repository.downloads > 0 {
                count(repository.downloads, .downloadIcon, strings.columnDownloads)
            }
        }
    }

    private var version: String {
        switch MarketplaceRepositoryStanding(repository) {
        case .updateAvailable:
            strings.repositoryVersionUpdate(repository.installedVersion, repository.availableVersion)
        case .updateSkipped:
            strings.repositoryVersionSkipped(repository.installedVersion, repository.availableVersion)
        case .notInstalled, .pendingRestart, .upToDate:
            repository.installedVersion
        }
    }

    private func count(_ number: Int, _ icon: MaterialDesignIcons, _ label: String) -> some View {
        HStack(spacing: DesignSystem.Spaces.micro) {
            MaterialDesignIconsImage(icon: icon, size: 14)
            Text(number.formatted(.number.notation(.compactName).locale(locale)))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(label)
        .accessibilityValue(number.formatted(.number.locale(locale)))
    }
}

#Preview {
    HAInsetList {
        ForEach(MarketplaceRepository.list(from: .array(DashboardMarketplacePreviewServer.repositories))) {
            MarketplaceRepositoryRow(repository: $0)
        }
    }
}
