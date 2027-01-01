import SwiftUI

/// Turns the colors a dashboard configuration names into colors: the frontend's `computeCssColor`.
public enum DashboardColor {
    /// - Parameter name: one of the frontend's theme colors (`red`, `deep-orange`, `primary`…) or
    ///   a CSS hex color. `nil` when the configuration names something else.
    public static func color(named name: String?) -> Color? {
        guard let name, !name.isEmpty else {
            return nil
        }
        switch name {
        case "primary":
            return .haPrimary
        case "accent":
            return FrontendColors.accentColor.color
        case "state", "none":
            return nil
        default:
            if name.hasPrefix("#") {
                return Color(hex: name)
            }
            return FrontendColors(rawValue: "--\(name)-color")?.color
        }
    }
}
