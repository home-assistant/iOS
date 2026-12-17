#if !os(watchOS)
import HAIconic
import SwiftUI

/// A choice among a few named options, in the box the frontend's forms give a field: the label
/// over the option chosen, and an arrow that opens the list. The SwiftUI counterpart of
/// `ha-select`; the list itself is the system's menu.
public struct HASelect<ID: Hashable>: View {
    private let label: String
    private let options: [HASelectOption<ID>]
    private let icon: MaterialDesignIcons?
    @Binding private var selection: ID

    /// - Parameter icon: A glyph ahead of the label, for a choice that has one to show.
    public init(
        label: String,
        options: [HASelectOption<ID>],
        selection: Binding<ID>,
        icon: MaterialDesignIcons? = nil
    ) {
        self.label = label
        self.options = options
        _selection = selection
        self.icon = icon
    }

    private var selectedTitle: String? {
        options.first { $0.id == selection }?.title
    }

    public var body: some View {
        Menu {
            Picker(label, selection: $selection) {
                ForEach(options) { option in
                    Text(option.title).tag(option.id)
                }
            }
        } label: {
            HAFormFieldBox {
                HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                    if let icon {
                        MaterialDesignIconsImage(icon: icon, size: 24)
                            .foregroundStyle(Color.haOnNeutralQuiet)
                    }
                    ZStack(alignment: .topLeading) {
                        Text(label)
                            .font(.system(
                                size: selectedTitle == nil
                                    ? HAFormFieldMetrics.valueFontSize
                                    : HAFormFieldMetrics.labelFontSize
                            ))
                            .foregroundStyle(Color.haOnNeutralQuiet)
                            .frame(maxHeight: .infinity, alignment: selectedTitle == nil ? .center : .top)
                            .padding(.top, selectedTitle == nil ? .zero : HAFormFieldMetrics.labelTop)
                        if let selectedTitle {
                            Text(selectedTitle)
                                .font(.system(size: HAFormFieldMetrics.valueFontSize))
                                .foregroundStyle(Color(uiColor: .label))
                                .padding(.top, HAFormFieldMetrics.valueTop)
                        }
                    }
                    .lineLimit(1)
                    Spacer(minLength: .zero)
                    MaterialDesignIconsImage(icon: .menuDownIcon, size: 24)
                        .foregroundStyle(Color.haOnNeutralQuiet)
                }
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel(label)
        .accessibilityValue(selectedTitle ?? "")
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HASelect(
            label: "Show as",
            options: [HASelectOption(id: "door", title: "Door"), HASelectOption(id: "window", title: "Window")],
            selection: .constant("door")
        )
        HASelect(
            label: "Area",
            options: [HASelectOption(id: "kitchen", title: "Kitchen")],
            selection: .constant(""),
            icon: .textureBoxIcon
        )
    }
    .padding()
}

extension HASelect: FrontendComponent {
    public static var frontendComponentName: String { "ha-select" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
