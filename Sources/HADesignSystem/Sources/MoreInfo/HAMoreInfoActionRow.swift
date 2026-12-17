#if !os(watchOS)
import SwiftUI

/// The plain buttons under an entity's details, centred in a row: the `.actions` of the
/// frontend's more-info controls, with its small plain `ha-button`s.
struct HAMoreInfoActionRow: View {
    let actions: [HAMoreInfoAction]

    /// A small `ha-button`: 32 points tall, 12 beside its words.
    private static let buttonHeight: CGFloat = 32

    var body: some View {
        HStack(spacing: .zero) {
            ForEach(actions) { action in
                Button(action.title, action: action.action)
                    .buttonStyle(.plain)
                    .haHapticOnTap()
                    .font(.system(size: 14, weight: .medium))
                    .foregroundStyle(action.isDisabled ? Color.haDisabledText : Color.haPrimary)
                    .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                    .frame(height: Self.buttonHeight)
                    .disabled(action.isDisabled)
            }
        }
        .frame(maxWidth: .infinity)
        // `.actions { margin: var(--ha-space-2) 0 }`
        .padding(.vertical, DesignSystem.Spaces.one)
    }
}

#Preview {
    HAMoreInfoActionRow(actions: [
        HAMoreInfoAction(id: "increment", title: "Increment") {},
        HAMoreInfoAction(id: "decrement", title: "Decrement", isDisabled: true) {},
        HAMoreInfoAction(id: "reset", title: "Reset") {},
    ])
    .padding()
}
#endif
