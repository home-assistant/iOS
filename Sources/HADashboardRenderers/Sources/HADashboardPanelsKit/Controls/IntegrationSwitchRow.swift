import HADashboardUIKit
import SwiftUI

/// A switch as a row of a grouped list (`ha-list-item-switch` inside a list in a card): the
/// design system's switch row, with the row's own padding and background.
public struct IntegrationSwitchRow: View {
    private let headline: String
    private let supportingText: String?
    @Binding private var isOn: Bool

    public init(headline: String, supportingText: String? = nil, isOn: Binding<Bool>) {
        self.headline = headline
        self.supportingText = supportingText
        _isOn = isOn
    }

    public var body: some View {
        HAListItemSwitch(headline: headline, supportingText: supportingText, isOn: $isOn)
            .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
            .haThemedText()
            .background(Color.haCardBackground)
    }
}

#Preview {
    HAGroupedList {
        IntegrationSwitchRow(
            headline: "Identify on join",
            supportingText: "Show an identify effect",
            isOn: .constant(true)
        )
    }
    .padding()
}
