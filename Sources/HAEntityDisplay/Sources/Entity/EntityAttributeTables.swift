import Foundation

/// A port of the tables in the frontend's `src/data/entity/entity_attributes.ts` that the display
/// of an attribute reads: which attributes carry which unit, and which are written in a way of
/// their own.
public enum EntityAttributeTables {
    /// Attributes that are temperatures, written with the server's temperature unit
    /// (`TEMPERATURE_ATTRIBUTES`).
    public static let temperatureAttributes: Set<EntityAttributeName> = [
        .temperature,
        .currentTemperature,
        .targetTemperature,
        .targetTempTemp,
        .targetTempHigh,
        .targetTempLow,
        .targetTempStep,
        .minTemp,
        .maxTemp,
    ]

    /// The unit of the attributes that have a fixed one, per domain (`DOMAIN_ATTRIBUTES_UNITS`).
    public static let domainAttributeUnits: [EntityDomain: [EntityAttributeName: DisplayUnit]] = [
        .climate: [
            .humidity: .percent,
            .currentHumidity: .percent,
            .targetHumidityLow: .percent,
            .targetHumidityHigh: .percent,
            .targetHumidityStep: .percent,
            .minHumidity: .percent,
            .maxHumidity: .percent,
        ],
        .cover: [
            .currentPosition: .percent,
            .currentTiltPosition: .percent,
        ],
        .fan: [
            .percentage: .percent,
        ],
        .humidifier: [
            .humidity: .percent,
            .currentHumidity: .percent,
            .minHumidity: .percent,
            .maxHumidity: .percent,
            .targetHumidityStep: .percent,
        ],
        .light: [
            .colorTemp: .mired,
            .maxMireds: .mired,
            .minMireds: .mired,
            .colorTempKelvin: .kelvin,
            .minColorTempKelvin: .kelvin,
            .maxColorTempKelvin: .kelvin,
            .brightness: .percent,
        ],
        .sun: [
            .azimuth: .degree,
            .elevation: .degree,
        ],
        .valve: [
            .currentPosition: .percent,
        ],
        .sensor: [
            .batteryLevel: .percent,
        ],
        .mediaPlayer: [
            .volumeLevel: .percent,
        ],
    ]

    /// The unit of an attribute that has a fixed one in its domain.
    public static func unit(domain: String, attribute: String) -> DisplayUnit? {
        guard let domain = EntityDomain(rawValue: domain),
              let attribute = EntityAttributeName(rawValue: attribute) else {
            return nil
        }
        return domainAttributeUnits[domain]?[attribute]
    }

    /// The value of an attribute that is not written as the plain number it is, or `nil` for one
    /// that is (`DOMAIN_ATTRIBUTES_FORMATERS`).
    ///
    /// A light's brightness of 0 to 255 and a media player's volume of 0 to 1 become percentages,
    /// a media duration in seconds becomes a clock, and a year is kept from getting a thousands
    /// separator.
    public static func formattedValue(
        domain: String,
        attribute: String,
        value: Double,
        locale: FrontendLocale
    ) -> String? {
        guard let domain = EntityDomain(rawValue: domain),
              let attribute = EntityAttributeName(rawValue: attribute) else {
            return nil
        }
        switch (domain, attribute) {
        case (.light, .brightness):
            return JSNumber.string(from: JSNumber.round((value / 255) * 100))
        case (.mediaPlayer, .volumeLevel):
            return JSNumber.string(from: JSNumber.round(value * 100))
        case (.mediaPlayer, .mediaDuration):
            let hours = (value / 3600).rounded(.down)
            let minutes = (value.truncatingRemainder(dividingBy: 3600) / 60).rounded(.down)
            let seconds = value.truncatingRemainder(dividingBy: 60)
            // A duration with a fraction of a second makes the browser's formatter throw. It is
            // written as a plain number here.
            return try? DurationFormatting.formatDurationDigital(
                locale,
                DurationData(hours: hours, minutes: minutes, seconds: seconds)
            )
        case (.inputDatetime, .year):
            return JSNumber.string(from: value)
        default:
            return nil
        }
    }
}
