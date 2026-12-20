import HAKit

/// Which colour features a light can show and what they send: the frontend's
/// `hui-light-color-temp-card-feature`, `hui-light-color-card-feature` and
/// `hui-light-color-favorites-card-feature`, with the helpers of `data/light.ts` they use.
public enum LightColorRules {
    /// The range of whites a light that does not give its own is drawn with: the frontend's
    /// `DEFAULT_MIN_KELVIN` and `DEFAULT_MAX_KELVIN`.
    public static let defaultKelvinRange: ClosedRange<Double> = 2700 ... 6500

    private static func modes(_ entity: HAEntity) -> Set<LightColorMode> {
        LightColorMode.modes(from: entity.attributes.dictionary["supported_color_modes"])
    }

    private static func isLight(_ entity: HAEntity) -> Bool {
        entity.domain == Domain.light.rawValue
    }

    /// Whether the light can be set to a white by its temperature: `light-color-temp`.
    public static func supportsColorTemperature(_ entity: HAEntity) -> Bool {
        isLight(entity) && modes(entity).contains(.colorTemperature)
    }

    /// Whether the light can be set to a colour: `light-color`, `lightSupportsColor`.
    public static func supportsColor(_ entity: HAEntity) -> Bool {
        isLight(entity) && modes(entity).supportColor
    }

    /// Whether the light has favourite colours to offer: `lightSupportsFavoriteColors`.
    public static func supportsFavoriteColors(_ entity: HAEntity) -> Bool {
        supportsColor(entity) || supportsColorTemperature(entity)
    }

    /// The whites the light can take, in kelvin.
    public static func kelvinRange(_ entity: HAEntity) -> ClosedRange<Double> {
        let attributes = DashboardEntityAttributes(entity)
        let low = attributes.number("min_color_temp_kelvin") ?? defaultKelvinRange.lowerBound
        let high = attributes.number("max_color_temp_kelvin") ?? defaultKelvinRange.upperBound
        return low ... max(high, low)
    }

    /// The white the light is set to, in kelvin, if it says.
    public static func kelvin(_ entity: HAEntity) -> Double? {
        DashboardEntityAttributes(entity).number("color_temp_kelvin")
    }

    /// The light's colour as a hue (0 to 360) and a saturation (0 to 100), if it says.
    public static func hsColor(_ entity: HAEntity) -> (hue: Double, saturation: Double)? {
        let color = DashboardEntityAttributes(entity).numbers("hs_color")
        guard color.count == 2 else {
            return nil
        }
        return (color[0], color[1])
    }

    /// Whether the light is showing a colour rather than a white: `lightIsInColorMode`.
    public static func isInColorMode(_ entity: HAEntity) -> Bool {
        DashboardEntityAttributes(entity).string("color_mode").map { LightColorMode(mode: $0).isColor } ?? false
    }

    /// What `light.turn_on` is sent with to move the hue: the light keeps its saturation if it is
    /// showing a colour, and takes a full one if it is showing a white.
    public static func data(hue: Double, of entity: HAEntity) -> [String: HADashboardValue] {
        let saturation = hsColor(entity)?.saturation ?? 0
        let keepsSaturation = saturation != 0 && isInColorMode(entity)
        return ["hs_color": .array([.number(hue.rounded()), .number(keepsSaturation ? saturation : 100)])]
    }

    /// What `light.turn_on` is sent with to move the saturation, at the light's hue.
    public static func data(saturation: Double, of entity: HAEntity) -> [String: HADashboardValue] {
        ["hs_color": .array([.number(hsColor(entity)?.hue ?? 0), .number(saturation.rounded())])]
    }

    /// What `light.turn_on` is sent with to set the white.
    public static func data(kelvin: Double) -> [String: HADashboardValue] {
        ["color_temp_kelvin": .number(kelvin.rounded())]
    }

    /// Which sliders a `light-color` feature shows: the hue unless it asks for the saturation
    /// alone, the saturation unless it asks for the hue alone. The hue when it does not say; both
    /// for a word the frontend does not know either.
    public static func shows(_ control: HADashboardLightColorControl?) -> (hue: Bool, saturation: Bool) {
        switch control ?? .hue {
        case .hue: (true, false)
        case .saturation: (false, true)
        case .hueSaturation, .unknown: (true, true)
        }
    }
}
