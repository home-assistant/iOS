import HADashboardUIKit
import SwiftUI

/// The heading over a part of a list, with what can be done with all of it at its end.
struct MarketplaceListHeader: View {
    let title: String
    var action: String?
    var onAction: () -> Void = {}

    var body: some View {
        HStack(alignment: .firstTextBaseline) {
            Text(title)
                .accessibilityAddTraits(.isHeader)
            Spacer(minLength: DesignSystem.Spaces.one)
            if let action {
                Button(action, action: onAction)
                    .buttonStyle(.borderless)
                    .haFont(.subheadline)
                    .foregroundStyle(Color.haPrimary)
            }
        }
        .textCase(nil)
    }
}

#Preview {
    HAInsetList {
        Section {
            Text(verbatim: "Row")
        } header: {
            MarketplaceListHeader(title: "Popular", action: "See all")
        }
    }
}
