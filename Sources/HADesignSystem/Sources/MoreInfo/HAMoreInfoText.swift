#if !os(watchOS)
import HAIconic
import SwiftUI

/// The more-info dialog of an `input_text` or a `text`: the entity's row with a field holding its
/// value. The SwiftUI counterpart of the frontend's `state-card-input_text`, which `state-card-text`
/// shares; neither domain has a more-info control of its own.
public struct HAMoreInfoText: View {
    private let name: String
    private let icon: MaterialDesignIcons
    private let isPassword: Bool
    private let isUnavailable: Bool
    private let onSubmit: (() -> Void)?
    @Binding private var text: String
    @FocusState private var isEditing: Bool

    /// - Parameters:
    ///   - isPassword: Hides what is typed, for an entity in `password` mode.
    ///   - onSubmit: Called when editing ends, on submit or when the field loses focus, which is
    ///     when the frontend sends the new value.
    public init(
        name: String,
        icon: MaterialDesignIcons = .formTextboxIcon,
        text: Binding<String>,
        isPassword: Bool = false,
        isUnavailable: Bool = false,
        onSubmit: (() -> Void)? = nil
    ) {
        self.name = name
        self.icon = icon
        _text = text
        self.isPassword = isPassword
        self.isUnavailable = isUnavailable
        self.onSubmit = onSubmit
    }

    /// The frontend's filled fields are 56 points tall.
    private static var fieldHeight: CGFloat { 56 }

    public var body: some View {
        HAMoreInfoBadgeRow(icon: icon) {
            VStack(alignment: .leading, spacing: .zero) {
                Text(name)
                    .font(.system(size: 11))
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
                    .lineLimit(1)
                Group {
                    if isPassword {
                        SecureField("", text: $text)
                    } else {
                        TextField("", text: $text)
                    }
                }
                .font(.system(size: 14))
                .focused($isEditing)
                .accessibilityLabel(Text(name))
            }
            .padding(.horizontal, DesignSystem.Spaces.two)
            .frame(height: Self.fieldHeight)
            .background(Color.haNeutralQuietFill)
            .clipShape(TopRoundedRectangle(cornerRadius: DesignSystem.CornerRadius.half))
            .overlay(alignment: .bottom) {
                Rectangle()
                    .fill(isEditing ? Color.haPrimary : Color.haDivider)
                    .frame(height: isEditing ? 2 : DesignSystem.Border.Width.default)
            }
            .disabled(isUnavailable)
            .onSubmit { isEditing = false }
            .onChange(of: isEditing) { editing in
                if !editing {
                    onSubmit?()
                }
            }
        }
        // The frontend's field keeps a line under it for a hint, used or not.
        .padding(.bottom, DesignSystem.Spaces.one)
    }
}

#Preview {
    VStack(spacing: DesignSystem.Spaces.two) {
        HAMoreInfoText(
            name: "Text",
            text: .constant("Hello world")
        )
        HAMoreInfoText(
            name: "Password",
            text: .constant("secret"),
            isPassword: true
        )
    }
    .padding()
}

extension HAMoreInfoText: FrontendComponent {
    public static var frontendComponentName: String { "state-card-input_text" }
    public static var frontendComponentVersion: String { "2026-10-12" }
}

#endif
