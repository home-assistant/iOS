#if !os(watchOS)
import SwiftUI

/// The hairline between two sets of buttons in an ``HAIconButtonGroup``: the frontend's
/// `.separator` slotted into `ha-icon-button-group`.
public struct HAIconButtonGroupSeparator: View {
    public init() {}

    public var body: some View {
        Rectangle()
            // `rgba(var(--rgb-primary-text-color), 0.15)`
            .fill(Color(uiColor: .label).opacity(0.15))
            .frame(width: 1, height: 40)
            .padding(.horizontal, 1)
            .accessibilityHidden(true)
    }
}

#Preview {
    HAIconButtonGroup {
        HAIconButtonToggle(icon: .powerIcon, label: "Power", isSelected: .constant(false))
        HAIconButtonGroupSeparator()
        HAIconButtonToggle(icon: .brightness6Icon, label: "Brightness", isSelected: .constant(true))
    }
    .padding()
}
#endif
