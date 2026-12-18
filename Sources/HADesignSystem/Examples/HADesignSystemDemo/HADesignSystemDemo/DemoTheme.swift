import HADesignSystem

/// The themes the demo can draw the components in: the frontend's defaults, and two example
/// palettes built by hand the way a Home Assistant theme would set its variables.
///
/// A palette maps the frontend's colour variables (without the leading `--`) to a colour in light
/// mode and in dark mode. Dark mode only lists what it changes; the rest keeps its light colour.
enum DemoTheme: String, CaseIterable, Identifiable {
    case standard
    case ocean
    case sunset

    var id: String {
        rawValue
    }

    var title: String {
        switch self {
        case .standard: "Default"
        case .ocean: "Ocean"
        case .sunset: "Sunset"
        }
    }

    /// `nil` draws the frontend's default colours.
    var palette: HAThemePalette? {
        switch self {
        case .standard:
            nil
        case .ocean:
            Self.palette(
                id: rawValue,
                primary: 0x1E5AA8,
                accent: 0x00897B,
                onPrimary: 0xFFFFFF,
                lightBackground: 0xEEF4FB,
                lightCard: 0xFFFFFF,
                darkBackground: 0x0B1726,
                darkCard: 0x13263D
            )
        case .sunset:
            Self.palette(
                id: rawValue,
                primary: 0xD84315,
                accent: 0x8E24AA,
                onPrimary: 0xFFFFFF,
                lightBackground: 0xFFF4EC,
                lightCard: 0xFFFFFF,
                darkBackground: 0x1E1210,
                darkCard: 0x2E1C18
            )
        }
    }

    // swiftlint:disable:next function_parameter_count
    private static func palette(
        id: String,
        primary: UInt32,
        accent: UInt32,
        onPrimary: UInt32,
        lightBackground: UInt32,
        lightCard: UInt32,
        darkBackground: UInt32,
        darkCard: UInt32
    ) -> HAThemePalette {
        let shared: [String: HAThemeRGBA] = [
            "primary-color": rgba(primary),
            "accent-color": rgba(accent),
            "state-active-color": rgba(primary),
            "state-light-active-color": rgba(accent),
            "ha-color-fill-primary-loud-resting": rgba(primary),
            "ha-color-on-primary-loud": rgba(onPrimary),
            "ha-color-border-primary-quiet": rgba(primary, alpha: 0.4),
            "ha-color-fill-primary-normal-resting": rgba(primary, alpha: 0.16),
            "ha-color-on-primary-normal": rgba(primary),
        ]
        let light = shared.merging([
            "primary-background-color": rgba(lightBackground),
            "secondary-background-color": rgba(lightBackground),
            "card-background-color": rgba(lightCard),
        ]) { _, new in new }
        let dark: [String: HAThemeRGBA] = [
            "primary-background-color": rgba(darkBackground),
            "secondary-background-color": rgba(darkBackground),
            "card-background-color": rgba(darkCard),
        ]
        return HAThemePalette(id: id, light: light, dark: dark)
    }

    private static func rgba(_ hex: UInt32, alpha: Double = 1) -> HAThemeRGBA {
        HAThemeRGBA(
            red: Double((hex >> 16) & 0xFF),
            green: Double((hex >> 8) & 0xFF),
            blue: Double(hex & 0xFF),
            alpha: alpha
        )
    }
}
