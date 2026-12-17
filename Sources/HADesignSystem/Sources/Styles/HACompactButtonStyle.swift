#if !os(watchOS)
import SwiftUI

/// The frontend's button at the size its dialogs and forms use it: a 40pt pill with medium
/// 14pt words, filled for the action a form is for, or bare for the one beside it. The SwiftUI
/// counterpart of `ha-button` at its default size, where ``HAButtonStyle`` is the app's own
/// full-width button.
public struct HACompactButtonStyle: ButtonStyle {
    /// What the button is for, which decides its colour.
    public enum Variant: String, CaseIterable, Sendable {
        /// The action the form is for.
        case brand
        /// An action that cannot be taken back.
        case danger
    }

    /// How much the button stands out.
    public enum Appearance: String, CaseIterable, Sendable {
        /// Filled with the variant's colour.
        case filled
        /// Words in the variant's colour on nothing.
        case plain
    }

    @Environment(\.isEnabled) private var isEnabled
    private let variant: Variant
    private let appearance: Appearance

    public init(variant: Variant = .brand, appearance: Appearance = .filled) {
        self.variant = variant
        self.appearance = appearance
    }

    static var height: CGFloat { 40 }

    private var color: Color {
        switch variant {
        case .brand: .haPrimary
        case .danger: .haErrorColor
        }
    }

    public func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .medium))
            .foregroundStyle(foreground)
            .padding(.horizontal, DesignSystem.Spaces.two)
            .frame(minHeight: Self.height)
            .background(background.opacity(configuration.isPressed ? 0.8 : 1))
            .clipShape(Capsule())
            .contentShape(Capsule())
            .onChange(of: configuration.isPressed) { isPressed in
                if isPressed {
                    HADesignSystemEnvironment.current.playHaptic(.tap)
                }
            }
    }

    private var foreground: Color {
        guard isEnabled else {
            return appearance == .filled ? .white : .haDisabledText
        }
        return appearance == .filled ? .white : color
    }

    private var background: Color {
        guard appearance == .filled else {
            return .clear
        }
        return isEnabled ? color : .haDisabled
    }
}

public extension ButtonStyle where Self == HACompactButtonStyle {
    /// The frontend's button at the size its forms use it.
    static func haCompact(
        _ variant: HACompactButtonStyle.Variant = .brand,
        appearance: HACompactButtonStyle.Appearance = .filled
    ) -> HACompactButtonStyle {
        HACompactButtonStyle(variant: variant, appearance: appearance)
    }
}

#Preview {
    HStack {
        Button("Delete") {}.buttonStyle(.haCompact(.danger, appearance: .plain))
        Button("Delete") {}.buttonStyle(.haCompact(.danger, appearance: .plain)).disabled(true)
        Button("Update") {}.buttonStyle(.haCompact())
        Button("Update") {}.buttonStyle(.haCompact()).disabled(true)
    }
    .padding()
}

extension HACompactButtonStyle: FrontendComponent {
    public static var frontendComponentName: String { "ha-button" }
    public static var frontendComponentVersion: String { "2026-11-25" }
}

#endif
