#if !os(watchOS)
import SwiftUI

/// A swatch of a colour a light can be set to with one tap, as wide as it is given: the row of
/// favourites a light's tile can show.
///
/// Frontend counterpart: `ha-favorite-color-button`, which `hui-light-color-favorites-card-feature`
/// stretches into a pill with the feature's corners.
public struct HAFavoriteColorButton: View {
    private let color: Color
    private let isPale: Bool
    private let label: String
    private let isDisabled: Bool
    private let action: () -> Void

    @Environment(\.haControlCornerRadius) private var containerCornerRadius

    /// - Parameters:
    ///   - isPale: the colour is too close to the card's own to show without an outline: the
    ///     frontend outlines a colour whose luminance is over 0.8.
    ///   - label: what the button does, for assistive technologies.
    ///   - isDisabled: drawn grey and faint, as for a light that is unavailable.
    public init(
        color: Color,
        isPale: Bool,
        label: String,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.color = color
        self.isPale = isPale
        self.label = label
        self.isDisabled = isDisabled
        self.action = action
    }

    public var body: some View {
        Button(action: action) {
            Group {
                // `--ha-favorite-color-button-border-radius`: a pill, unless the container rounds
                // its controls less.
                if let containerCornerRadius {
                    RoundedRectangle(cornerRadius: containerCornerRadius)
                        .fill(color)
                        .overlay {
                            if isPale {
                                RoundedRectangle(cornerRadius: containerCornerRadius)
                                    .strokeBorder(Color(uiColor: .separator), lineWidth: 1)
                            }
                        }
                } else {
                    Capsule()
                        .fill(color)
                        .overlay {
                            if isPale {
                                Capsule().strokeBorder(Color(uiColor: .separator), lineWidth: 1)
                            }
                        }
                }
            }
        }
        .buttonStyle(.plain)
        .haHapticOnTap()
        .disabled(isDisabled)
        .grayscale(isDisabled ? 1 : 0)
        .opacity(isDisabled ? 0.5 : 1)
        .accessibilityLabel(Text(label))
    }
}

#Preview {
    HStack(spacing: DesignSystem.Spaces.one) {
        HAFavoriteColorButton(color: .orange, isPale: false, label: "Set favorite color 1") {}
        HAFavoriteColorButton(color: .white, isPale: true, label: "Set favorite color 2") {}
        HAFavoriteColorButton(color: .blue, isPale: false, label: "Set favorite color 3", isDisabled: true) {}
    }
    .frame(height: 42)
    .padding()
}

extension HAFavoriteColorButton: FrontendComponent {
    public static var frontendComponentName: String { "ha-favorite-color-button" }
    public static var frontendComponentVersion: String { "2026-12-18" }
}

#endif
