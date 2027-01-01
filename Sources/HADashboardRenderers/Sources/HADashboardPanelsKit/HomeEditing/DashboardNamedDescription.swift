import HADashboardUIKit
import SwiftUI

/// A name and what it means in one paragraph, the name in the colour of primary text.
struct DashboardNamedDescription: View {
    @Environment(\.haTextColors) private var textColors
    let name: String
    let description: String
    let weight: Font.Weight
    let separator: String

    var body: some View {
        Text("\(Text(name).fontWeight(weight).foregroundColor(textColors.primary))\(separator)\(description)")
    }
}

#Preview {
    DashboardNamedDescription(name: "Alert", description: "Needs attention now", weight: .medium, separator: ": ")
        .haSecondaryText()
}
