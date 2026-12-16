import Foundation

/// Turns the name the server gives an icon (`mdi:lightbulb-on`) into the name the icon font knows
/// it by.
///
/// The app that shows the dashboards knows more than the spelling: icons the font renamed since a
/// configuration was written. It replaces ``normalize`` once, at launch, so that every icon the
/// renderer looks up by name goes through the same table as the rest of the app.
public enum DashboardIconNames {
    /// The prefixes the frontend answers with a Material Design icon: `MDI_PREFIXES` in its
    /// `data/iconsets.ts`.
    private static let prefixes = ["mdi:", "hass:", "hassio:", "hademo:"]

    public static var normalize: (_ name: String) -> String = { name in
        let bare = prefixes.first(where: name.hasPrefix).map { String(name.dropFirst($0.count)) } ?? name
        return bare.replacingOccurrences(of: ":", with: "_").replacingOccurrences(of: "-", with: "_")
    }
}
