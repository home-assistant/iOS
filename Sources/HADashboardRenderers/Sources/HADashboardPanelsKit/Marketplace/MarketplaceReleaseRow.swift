import HADashboardUIKit
import HAEntityDisplayKit
import SFSafeSymbols
import SwiftUI

/// A version of a repository to choose from.
struct MarketplaceReleaseRow: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.dashboardPanelNow) private var now
    @Environment(\.locale) private var locale
    let release: MarketplaceRelease
    let isInstalled: Bool
    let isLatest: Bool
    let isSelected: Bool
    let onSelect: () -> Void

    var body: some View {
        Button(action: onSelect) {
            HStack(spacing: DesignSystem.Spaces.one) {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.micro) {
                    Text(release.tag)
                        .haFont(.body)
                        .haTextStyle(.primary)
                    if !details.isEmpty {
                        Text(details)
                            .haFont(.footnote)
                            .haTextStyle(.secondary)
                    }
                }
                .multilineTextAlignment(.leading)
                .frame(maxWidth: .infinity, alignment: .leading)
                if isInstalled {
                    HALabel(strings.dialogInstallReleaseInstalled, dense: true)
                }
                if isLatest {
                    HALabel(strings.dialogInstallReleaseLatest, dense: true)
                }
                Image(systemSymbol: .checkmark)
                    .haFont(.body.weight(.semibold))
                    .foregroundStyle(Color.haPrimary)
                    .opacity(isSelected ? 1 : 0)
                    .accessibilityHidden(true)
            }
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    private var details: String {
        [
            release.isPreRelease ? strings.dialogInstallPreRelease : nil,
            release.publishedAt.map {
                HARelativeTime.text(for: $0, relativeTo: now ?? Date(), locale: locale)
            },
            release.title,
        ].compactMap { $0 }.joined(separator: " · ")
    }
}

#Preview {
    HAInsetList {
        MarketplaceReleaseRow(
            release: MarketplaceRelease(tag: "v2.5.0b1", name: "Batteries", publishedAt: .now, isPreRelease: true),
            isInstalled: false, isLatest: false, isSelected: false
        ) {}
        MarketplaceReleaseRow(
            release: MarketplaceRelease(tag: "v2.4.1"), isInstalled: true, isLatest: true, isSelected: true
        ) {}
    }
}
