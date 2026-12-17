#if !os(watchOS)
import HAIconic
import SwiftUI

/// A label and a value as the content of a row that can be tapped: the `link-row` of the
/// frontend's detail views, with an optional glyph after the value.
public struct HAListItemLink: View {
    private let label: String
    private let value: String
    private let valueIcon: MaterialDesignIcons?

    public init(label: String, value: String, valueIcon: MaterialDesignIcons? = nil) {
        self.label = label
        self.value = value
        self.valueIcon = valueIcon
    }

    public var body: some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            HAListItemValueLayout {
                Text(label)
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Text(value)
                    .foregroundStyle(Color(uiColor: .label))
                    .multilineTextAlignment(.trailing)
            }
            if let valueIcon {
                MaterialDesignIconsImage(icon: valueIcon, size: 24)
                    .foregroundStyle(Color(uiColor: .label).opacity(0.75))
                    .accessibilityHidden(true)
            }
        }
        .font(.system(size: 14))
    }
}

#Preview {
    HAListItemLink(label: "Area", value: "Kitchen", valueIcon: .sofaIcon)
        .padding()
}
#endif
