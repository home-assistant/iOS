import HADashboardUIKit
import SwiftUI

/// What a row that leads to another page says, drawn as the rows of the design system's lists
/// are, for a link that has to be a navigation link and so cannot be an `HAListItemButton`.
struct DashboardVoiceRowLabel: View {
    @Environment(\.haTextColors) private var textColors
    let headline: String
    var supportingText: String?

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.two) {
            HAListItemText(headline: headline, supportingText: supportingText)
                .frame(maxWidth: .infinity, alignment: .leading)
            HAListItemIcon(icon: .chevronRightIcon)
                .foregroundStyle(textColors.primary.opacity(0.75))
        }
        .haFont(.system(size: 14))
        .haTextStyle(.primary)
        .padding(.vertical, DesignSystem.Spaces.oneAndHalf)
        .padding(.horizontal, DesignSystem.Spaces.two)
        .frame(maxWidth: .infinity, minHeight: 48)
        .contentShape(Rectangle())
        .haThemedFont()
    }
}

#Preview {
    DashboardVoiceRowLabel(headline: "3 entities exposed")
}
