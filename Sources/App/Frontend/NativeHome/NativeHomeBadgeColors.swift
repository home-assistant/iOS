import Shared
import SwiftUI
import UIKit

/// What Native UI draws a count in: the accent colour of the theme it is drawn in, which is the one
/// the user picked in their profile when they did, and what the theme writes on it. The frontend's
/// sidebar has its counts in the same (`.badge` in `ha-sidebar.ts`).
///
/// The theme is the native home's own, not the one the web frontend last reported.
enum NativeHomeBadgeColors {
    static var background: Color {
        FrontendColors.accentColor.color
    }

    static var text: Color {
        Color(uiColor: UIColor { traits in
            guard let rgba = HAThemeStore.current?
                .color("--text-accent-color", isDark: traits.userInterfaceStyle == .dark) else {
                return UIColor(FrontendColors.textPrimaryColor.color).resolvedColor(with: traits)
            }
            return UIColor(red: rgba.red / 255, green: rgba.green / 255, blue: rgba.blue / 255, alpha: rgba.alpha)
        })
    }
}
