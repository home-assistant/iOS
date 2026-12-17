import SwiftUI

/// How a section's configured background is drawn: the frontend's `section-container`.
extension HADashboardSectionBackground {
    /// The space a background takes around its section, and what a section beside one is moved
    /// by to stay in line with it: `--ha-space-2`.
    static let padding = DesignSystem.Spaces.one
    /// `--ha-section-border-radius`, which defaults to `--ha-border-radius-xl`.
    static let cornerRadius = DesignSystem.CornerRadius.two

    /// How opaque the background is, from 0 to 1: its own opacity, or the frontend's default.
    var fillOpacity: Double {
        min(max(opacity ?? Self.defaultOpacity, 0), 100) / 100
    }

    /// What the background is painted with: the colour it names, or the theme's secondary
    /// background, at its opacity.
    var fill: Color {
        (DashboardColor.color(named: color) ?? Color.haSecondaryBackground).opacity(fillOpacity)
    }
}
