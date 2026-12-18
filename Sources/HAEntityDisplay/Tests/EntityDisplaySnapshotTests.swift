import Foundation
import HAEntityDisplay
import SnapshotTesting
import Testing

/// How every fixture entity reads, as a table: the state in words, and what a tile says about it.
/// A change to any rule shows up as a changed line in `__Snapshots__`.
struct EntityDisplaySnapshotTests {
    private func table(_ formatter: EntityDisplayFormatter) -> String {
        DisplayFixtures.entities.map { entity in
            "\(entity.entityId): \(formatter.stateDisplay(entity)) | \(formatter.stateContentText(entity))"
        }
        .joined(separator: "\n")
        // The no-break spaces the frontend writes are invisible in a diff.
        .replacingOccurrences(of: "\u{00A0}", with: "⍽")
        .replacingOccurrences(of: "\u{202F}", with: "⍽")
    }

    @Test func everyFixtureInEnglish() {
        assertSnapshot(of: table(.english(entities: DisplayFixtures.registry)), as: .lines)
    }

    @Test func everyFixtureInGerman() {
        var formatter = EntityDisplayFormatter.english(entities: DisplayFixtures.registry)
        formatter.locale = FrontendLocale(language: "de")
        assertSnapshot(of: table(formatter), as: .lines)
    }

    @Test func everyFixtureWithTwentyFourHourTimesAndAComma() {
        var formatter = EntityDisplayFormatter.english(entities: DisplayFixtures.registry)
        formatter.locale = FrontendLocale(language: "en", numberFormat: .decimalComma, timeFormat: .twentyFour)
        assertSnapshot(of: table(formatter), as: .lines)
    }

    @Test func theAttributesOfAThermostat() {
        let formatter = EntityDisplayFormatter.english()
        let thermostat = DisplayEntity(entityId: "climate.thermostat", state: "heat", attributes: [
            "current_temperature": 19.5,
            "temperature": 21,
            "hvac_action": "heating",
            "preset_mode": "eco",
            "fan_modes": ["auto", "low"],
            "min_temp": 7,
            "max_temp": 35,
            "friendly_name": "Thermostat",
        ])
        let lines = thermostat.attributes.keys.sorted().map { attribute in
            "\(formatter.attributeNameDisplay(thermostat, attribute: attribute)): "
                + formatter.attributeValueDisplay(thermostat, attribute: attribute)
        }
        assertSnapshot(of: lines.joined(separator: "\n").replacingOccurrences(of: "\u{00A0}", with: "⍽"), as: .lines)
    }
}
