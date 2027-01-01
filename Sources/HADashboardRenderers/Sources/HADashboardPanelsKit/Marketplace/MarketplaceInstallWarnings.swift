import HADashboardUIKit
import SwiftUI

/// What to know before a version is installed: that it takes the place of a built-in integration,
/// that this Home Assistant is too old for it, and that nobody but its authors answers for it.
struct MarketplaceInstallWarnings: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.locale) private var locale
    let plan: MarketplaceInstallPlan
    @Binding var isReplacementAccepted: Bool

    private var repository: MarketplaceRepository { plan.repository }

    var body: some View {
        if plan.details.replacesBuiltIn {
            let domain = repository.domain ?? ""
            Section {
                MarketplaceNoticeRow(
                    strings.dialogInstallReplacesBuiltInWarning(repository.name, domain),
                    title: strings.dialogInstallReplacesBuiltInTitle(domain),
                    kind: .error
                )
                if plan.asksForReplacement {
                    Toggle(strings.dialogInstallReplacesBuiltInConfirm, isOn: $isReplacementAccepted)
                        .haFont(.body)
                }
            }
        }
        if let block = plan.block {
            Section {
                MarketplaceNoticeRow(
                    "\(strings.text(of: block)) \(strings.dialogInstallOlderVersionHint)",
                    kind: .warning
                )
            }
        }
        if !repository.isInstalled {
            Section {
                MarketplaceNoticeRow(
                    strings.dialogInstallNewInstallWarning(
                        repository.name,
                        repository.authorNames.formatted(.list(type: .and).locale(locale))
                    ),
                    title: strings.dialogInstallNewInstallTitle,
                    kind: .warning
                )
            }
        }
    }
}

#Preview {
    let repository = MarketplaceRepository(
        id: "1", name: "Sun Extended", fullName: "nora/sun-extended", type: .integration, domain: "sun"
    )
    return HAInsetList {
        MarketplaceInstallWarnings(
            plan: MarketplaceInstallPlan(MarketplaceRepositoryDetails(repository: repository, replacesBuiltIn: true)),
            isReplacementAccepted: .constant(false)
        )
    }
}
