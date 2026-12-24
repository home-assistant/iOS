import Shared
import SwiftUI

/// What the settings are about, laid out as the iPhone app's splash screen: the logo in the middle, and whose
/// project it is at the bottom.
struct TVSettingsBranding: View {
    private static let logoSize: CGFloat = 270
    /// The logo is a little above the middle, as on the splash screen.
    private static let logoOffset: CGFloat = -40
    private static let foundationWidth: CGFloat = 440

    var body: some View {
        Image("Logo")
            .resizable()
            .scaledToFit()
            .frame(width: Self.logoSize, height: Self.logoSize)
            .offset(y: Self.logoOffset)
            .accessibilityLabel(Text(verbatim: "Home Assistant"))
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .overlay(alignment: .bottom) {
                VStack(spacing: 10) {
                    Text(L10n.OhfBranding.caption)
                        .font(.system(size: 23, weight: .semibold))
                        .foregroundStyle(.secondary)
                    Image("ohf-inline")
                        .resizable()
                        .scaledToFit()
                        .frame(width: Self.foundationWidth)
                        .accessibilityLabel(Text(verbatim: "Open Home Foundation"))
                }
            }
    }
}

#Preview {
    TVSettingsBranding()
}
