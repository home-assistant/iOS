#if !os(watchOS)
import HAIconic

/// What the weather is, as a weather entity's state says it.
///
/// Frontend counterpart: the keys of `weatherIcons` in `src/data/weather.ts`.
public enum HAWeatherCondition: String, CaseIterable, Sendable {
    case clearNight = "clear-night"
    case cloudy
    case exceptional
    case fog
    case hail
    case lightning
    case lightningRainy = "lightning-rainy"
    case partlyCloudy = "partlycloudy"
    case pouring
    case rainy
    case snowy
    case snowyRainy = "snowy-rainy"
    case sunny
    case windy
    case windyVariant = "windy-variant"

    /// The condition's glyph, for where there is no room for its illustration: `weatherIcons`.
    public var icon: MaterialDesignIcons {
        switch self {
        case .clearNight: .weatherNightIcon
        case .cloudy: .weatherCloudyIcon
        case .exceptional: .alertCircleOutlineIcon
        case .fog: .weatherFogIcon
        case .hail: .weatherHailIcon
        case .lightning: .weatherLightningIcon
        case .lightningRainy: .weatherLightningRainyIcon
        case .partlyCloudy: .weatherPartlyCloudyIcon
        case .pouring: .weatherPouringIcon
        case .rainy: .weatherRainyIcon
        case .snowy: .weatherSnowyIcon
        case .snowyRainy: .weatherSnowyRainyIcon
        case .sunny: .weatherSunnyIcon
        case .windy: .weatherWindyIcon
        case .windyVariant: .weatherWindyVariantIcon
        }
    }

    /// `weatherSVGs`: whether the frontend has an illustration of the condition.
    public var isIllustrated: Bool {
        self != .exceptional
    }

    /// `cloudyStates`: the conditions drawn with a cloud.
    var hasCloud: Bool {
        switch self {
        case .partlyCloudy, .cloudy, .fog, .windy, .windyVariant, .hail, .rainy, .snowy, .snowyRainy, .pouring,
             .lightning, .lightningRainy:
            true
        case .clearNight, .exceptional, .sunny:
            false
        }
    }

    /// `rainStates`.
    var hasRain: Bool {
        switch self {
        case .hail, .rainy, .pouring, .lightningRainy: true
        default: false
        }
    }

    /// `windyStates`.
    var hasWind: Bool {
        self == .windy || self == .windyVariant
    }

    /// `snowyStates`.
    var hasSnow: Bool {
        self == .snowy || self == .snowyRainy
    }

    /// `lightningStates`.
    var hasLightning: Bool {
        self == .lightning || self == .lightningRainy
    }
}
#endif
