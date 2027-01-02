#if !os(macOS)
import Shared
import SwiftUI
import UIKit

/// Turns the colours of a dashboard into the ones CarPlay draws icons in.
enum CarPlayDashboardColor {
    static func color(_ color: DashboardEntityColor) -> UIColor {
        let fallback = FrontendColors(rawValue: color.fallback.rawValue) ?? .stateInactiveColor
        if let named = self.color(named: color.configuredName) {
            return color.isActive ? named : UIColor(fallback.color)
        }
        if let rgb = color.lightRGB, rgb.count == 3 {
            return UIColor(red: rgb[0] / 255, green: rgb[1] / 255, blue: rgb[2] / 255, alpha: 1)
        }
        let variable = color.themeVariables.lazy.compactMap(FrontendColors.init(rawValue:)).first
        return UIColor((variable ?? fallback).color)
    }

    /// A colour as a card's configuration names it.
    static func color(named name: String?) -> UIColor? {
        DashboardColor.color(named: name).map { UIColor($0) }
    }
}
#endif
