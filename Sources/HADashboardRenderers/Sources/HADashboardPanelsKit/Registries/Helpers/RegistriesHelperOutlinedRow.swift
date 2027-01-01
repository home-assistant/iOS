import HADashboardUIKit
import SwiftUI

/// A row of a helper form's own lists (a dropdown's options, a schedule's time blocks), outlined
/// as `ha-input_select-form` outlines its options: a hairline border on the card's background.
struct RegistriesHelperOutlinedRow<Content: View>: View {
    @Environment(\.haRadii) private var radii

    @ViewBuilder var content: Content

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            content
        }
        .padding(.horizontal, DesignSystem.Spaces.two)
        .frame(minHeight: DesignSystem.Spaces.six)
        .background(
            RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.one))
                .fill(HAInsetListFill.card)
        )
        .overlay(
            RoundedRectangle(cornerRadius: radii(DesignSystem.CornerRadius.one))
                .strokeBorder(Color(uiColor: .separator), lineWidth: 1)
        )
    }
}

#Preview {
    RegistriesHelperOutlinedRow {
        Text("Home")
        Spacer(minLength: .zero)
    }
    .padding()
}
