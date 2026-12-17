#if !os(watchOS)
import SwiftUI

/// A text field as the frontend's forms have it: a filled box with a line under it, and a label
/// that sits in the box until there is something to read, then moves up over it. The SwiftUI
/// counterpart of `ha-input` in its default, Material appearance.
public struct HAInput<Start: View, End: View>: View {
    @FocusState private var isFocused: Bool
    @Binding private var text: String
    private let label: String
    private let prefix: String?
    private let placeholder: String?
    private let isRequired: Bool
    private let keepsCase: Bool
    private let start: Start
    private let end: End

    /// - Parameters:
    ///   - prefix: Text ahead of the value that is not part of it and cannot be edited: the
    ///     domain of an entity id.
    ///   - placeholder: What the box shows while it is empty and the label is up.
    ///   - isRequired: Marks the label with the frontend's asterisk.
    ///   - keepsCase: Leaves what is typed as it is typed, for ids and other names a machine
    ///     reads: no capitals, no corrections.
    ///   - start: What leads the box, usually an icon.
    ///   - end: What ends it, usually icon buttons that act on the value.
    public init(
        label: String,
        text: Binding<String>,
        prefix: String? = nil,
        placeholder: String? = nil,
        isRequired: Bool = false,
        keepsCase: Bool = false,
        @ViewBuilder start: () -> Start,
        @ViewBuilder end: () -> End
    ) {
        self.label = label
        _text = text
        self.prefix = prefix
        self.placeholder = placeholder
        self.isRequired = isRequired
        self.keepsCase = keepsCase
        self.start = start()
        self.end = end()
    }

    /// The label is up while there is a value under it or the field is being typed in.
    private var isLabelRaised: Bool {
        isFocused || !text.isEmpty || prefix != nil || placeholder != nil
    }

    public var body: some View {
        HAFormFieldBox(isFocused: isFocused) {
            HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
                start
                    .foregroundStyle(Color.haOnNeutralQuiet)
                ZStack(alignment: .leading) {
                    Text(isRequired ? "\(label)*" : label)
                        // The value's size at rest, three quarters of it once raised.
                        .font(.system(
                            size: isLabelRaised ? HAFormFieldMetrics.labelFontSize : HAFormFieldMetrics
                                .valueFontSize
                        ))
                        .foregroundStyle(isFocused ? Color.haPrimary : Color.haOnNeutralQuiet)
                        .lineLimit(1)
                        .frame(maxHeight: .infinity, alignment: isLabelRaised ? .top : .center)
                        .padding(.top, isLabelRaised ? HAFormFieldMetrics.labelTop : .zero)
                    HStack(spacing: .zero) {
                        if let prefix {
                            Text(prefix)
                                .foregroundStyle(.secondary)
                        }
                        TextField(isLabelRaised ? (placeholder ?? "") : "", text: $text)
                            .focused($isFocused)
                            .textInputAutocapitalization(keepsCase ? .never : .sentences)
                            .autocorrectionDisabled(keepsCase)
                    }
                    .font(.system(size: HAFormFieldMetrics.valueFontSize))
                    .frame(maxHeight: .infinity, alignment: .top)
                    .padding(.top, HAFormFieldMetrics.valueTop)
                }
                end
                    .foregroundStyle(Color.haOnNeutralQuiet)
            }
        }
        .animation(.easeOut(duration: 0.15), value: isLabelRaised)
        .contentShape(Rectangle())
        .onTapGesture {
            isFocused = true
        }
    }
}

public extension HAInput where Start == EmptyView, End == EmptyView {
    /// A field with nothing either side of its text.
    init(
        label: String,
        text: Binding<String>,
        prefix: String? = nil,
        placeholder: String? = nil,
        isRequired: Bool = false,
        keepsCase: Bool = false
    ) {
        self.init(
            label: label,
            text: text,
            prefix: prefix,
            placeholder: placeholder,
            isRequired: isRequired,
            keepsCase: keepsCase,
            start: { EmptyView() },
            end: { EmptyView() }
        )
    }
}

public extension HAInput where Start == EmptyView {
    /// A field with something after its text.
    init(
        label: String,
        text: Binding<String>,
        prefix: String? = nil,
        placeholder: String? = nil,
        isRequired: Bool = false,
        keepsCase: Bool = false,
        @ViewBuilder end: () -> End
    ) {
        self.init(
            label: label,
            text: text,
            prefix: prefix,
            placeholder: placeholder,
            isRequired: isRequired,
            keepsCase: keepsCase,
            start: { EmptyView() },
            end: end
        )
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAInput(label: "Name", text: .constant(""))
        HAInput(label: "Name", text: .constant("Kitchen Lights"))
        HAInput(label: "Entity ID", text: .constant("kitchen_lights"), prefix: "light.", isRequired: true) {
            MaterialDesignIconsImage(icon: .contentCopyIcon, size: 24)
        }
    }
    .padding()
}

extension HAInput: FrontendComponent {
    public static var frontendComponentName: String { "ha-input" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
