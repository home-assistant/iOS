import SwiftUI

/// The background a section is configured with: the frontend's `LovelaceSectionBackgroundConfig`,
/// as its `resolveSectionBackground` reads it.
///
/// A section says `background: true` for the theme's own, or names a colour, an opacity or both.
struct DashboardSectionBackground: Equatable {
    /// The colour by its name in the frontend's palette or as hex. `nil` is the theme's.
    let color: String?
    /// 0 to 100. `nil` is the frontend's default.
    let opacity: Double?

    /// `DEFAULT_SECTION_BACKGROUND_OPACITY`.
    static let defaultOpacity = 50.0
    /// The space a background takes around its section, and what a section beside one is moved
    /// by to stay in line with it: `--ha-space-2`.
    static let padding = DesignSystem.Spaces.one
    /// `--ha-section-border-radius`, which defaults to `--ha-border-radius-xl`.
    static let cornerRadius = DesignSystem.CornerRadius.two

    /// - Parameter value: a section's `background`. A section without one, or with `false`, has
    ///   no background.
    init?(_ value: HADashboardValue?) {
        if let isOn = value?.boolValue {
            guard isOn else { return nil }
            self.color = nil
            self.opacity = nil
        } else if let fields = value?.objectValue {
            self.color = fields["color"]?.stringValue
            self.opacity = fields["opacity"]?.doubleValue
        } else {
            return nil
        }
    }

    /// What the background is painted with: the colour it names, or the theme's secondary
    /// background, at its opacity.
    var fill: Color {
        (DashboardColor.color(named: color) ?? Color.haSecondaryBackground)
            .opacity(min(max(opacity ?? Self.defaultOpacity, 0), 100) / 100)
    }
}
