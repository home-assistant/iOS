import HADashboardUIKit
import SwiftUI

/// Says that a My Home Assistant link leads nowhere (`ha-marketplace-my-redirect`).
struct MarketplaceRedirectView: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    /// Whether the page is known and only the repository it needs is missing.
    let isIncomplete: Bool

    private static let faq = "https://my.home-assistant.io/faq.html#supported-pages"

    var body: some View {
        HAEmptyStateView(icon: .storeIcon) {
            Text(text)
                .haFont(.body)
                .multilineTextAlignment(.center)
                .tint(Color.haPrimary)
        }
        .padding(DesignSystem.Spaces.three)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .haInsetListPage()
        .navigationTitle(DashboardMarketplaceStrings.marketplaceName)
        .navigationBarTitleDisplayMode(.inline)
    }

    private var text: AttributedString {
        guard !isIncomplete else {
            return AttributedString(strings.myError)
        }
        let markdown = strings.myNotSupported("[\(strings.myFaqLink)](\(Self.faq))")
        return (try? AttributedString(markdown: markdown))
            ?? AttributedString(strings.myNotSupported(strings.myFaqLink))
    }
}

#Preview {
    NavigationStack {
        MarketplaceRedirectView(isIncomplete: false)
    }
}
