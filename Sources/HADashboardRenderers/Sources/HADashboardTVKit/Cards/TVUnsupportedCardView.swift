#if os(tvOS)
import SwiftUI

/// Stands where a card is that the television cannot draw yet, and says which.
struct TVUnsupportedCardView: View {
    @Environment(\.tvDashboardStrings) private var strings

    let type: String

    var body: some View {
        TVPanel {
            HStack(spacing: 20) {
                TVCardIcon(icon: .televisionOffIcon)
                TVCardText(text: strings.unsupportedCard(type), isSecondary: true)
                    .font(.system(size: 27))
            }
        }
    }
}

#Preview {
    TVUnsupportedCardView(type: "custom:mini-graph-card")
        .padding(80)
}
#endif
