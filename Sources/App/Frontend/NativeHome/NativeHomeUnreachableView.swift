import Shared
import SwiftUI

/// What stands where the home would be when there is nothing of it to draw, saved or fresh, and
/// the server is out of reach: Home Assistant's logo, what happened, and a way to try again.
///
/// The logo is the app's own asset. The Material Design Icons font the design system's empty
/// state draws its icons from still carries the logo Home Assistant had before 2023: the icon set
/// stopped taking brand icons, so its `home-assistant` glyph was never redrawn.
struct NativeHomeUnreachableView: View {
    let onRetry: () -> Void

    var body: some View {
        VStack(spacing: DesignSystem.Spaces.four) {
            Image(.logo)
                .resizable()
                .scaledToFit()
                .frame(width: Self.logoSize, height: Self.logoSize)
                .accessibilityHidden(true)
            Text(L10n.NativeHome.Error.title)
                .font(DesignSystem.Font.title3)
            Button(FrontendStrings.uiPanelConfigZhaAddDevicePageSearchAgain, action: onRetry)
                .buttonStyle(.primaryButton)
        }
        .multilineTextAlignment(.center)
        .frame(maxWidth: Self.maximumWidth)
        .padding(.horizontal, DesignSystem.Spaces.four)
        .padding(.vertical, DesignSystem.Spaces.eight)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
    }

    private static let logoSize: CGFloat = 64
    /// As wide as the design system's empty state lets its column grow.
    private static let maximumWidth: CGFloat = 500
}

#Preview {
    NativeHomeUnreachableView(onRetry: {})
}
