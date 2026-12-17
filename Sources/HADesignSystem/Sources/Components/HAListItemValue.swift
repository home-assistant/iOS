#if !os(watchOS)
import SwiftUI

/// A row that states a fact: its label on the leading side, its value on the trailing one. The
/// SwiftUI counterpart of the frontend's `ha-list-item-value`.
public struct HAListItemValue<Value: View>: View {
    private let label: String
    private let value: Value

    public init(label: String, @ViewBuilder value: () -> Value) {
        self.label = label
        self.value = value()
    }

    /// `--ha-row-item-min-height` of a value row.
    static var minHeight: CGFloat { 40 }
    /// `--ha-list-item-value-max-width`: how much of the row the value may take.
    static var valueWidthFraction: CGFloat { 0.6 }

    public var body: some View {
        HAListItemValueLayout {
            Text(label)
                .foregroundStyle(.secondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            value
                .multilineTextAlignment(.trailing)
        }
        .font(.system(size: 14))
        .padding(.vertical, DesignSystem.Spaces.one)
        .padding(.horizontal, HAGroupedList<EmptyView>.rowPadding)
        .frame(maxWidth: .infinity, minHeight: Self.minHeight)
        .background(Color.haCardBackground)
        .accessibilityElement(children: .combine)
    }
}

public extension HAListItemValue where Value == Text {
    /// A fact written as text.
    init(label: String, value: String) {
        self.init(label: label) { Text(value) }
    }
}

#Preview {
    HAGroupedList(header: "Attributes") {
        HAListItemValue(label: "Brightness", value: "71%")
        HAListItemValue(label: "Maximum color temperature (Kelvin)", value: "6,535 K")
        HAListItemValue(label: "Last changed", value: "December 17, 2026 at 3:09:28 PM")
    }
    .padding()
    .background(Color.haCardBackground)
}

extension HAListItemValue: FrontendComponent {
    public static var frontendComponentName: String { "ha-list-item-value" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
