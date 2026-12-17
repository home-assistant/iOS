import Foundation
import HAEntityDisplay
import Testing

/// Attribute display beyond the frontend's own tests: the tables of
/// `src/data/entity/entity_attributes.ts`, the weather units and the value types the frontend's
/// tests leave out.
struct AttributeDisplayFidelityTests {
    private let formatter = EntityDisplayFormatter.english()

    private func value(_ entityId: String, _ attributes: [String: Any], _ attribute: String) -> String {
        formatter.attributeValueDisplay(
            DisplayEntity(entityId: entityId, state: "on", attributes: attributes),
            attribute: attribute
        )
    }

    @Test func lightAttributes() {
        #expect(value("light.kitchen", ["brightness": 255], "brightness") == "100%")
        #expect(value("light.kitchen", ["brightness": 128], "brightness") == "50%")
        #expect(value("light.kitchen", ["brightness": 1], "brightness") == "0%")
        #expect(value("light.kitchen", ["color_temp_kelvin": 2700], "color_temp_kelvin") == "2,700\u{00A0}K")
        #expect(value("light.kitchen", ["color_temp": 370], "color_temp") == "370\u{00A0}mired")
    }

    @Test func brightnessPartsHaveNoLiteralInEnglish() {
        let light = DisplayEntity(entityId: "light.kitchen", state: "on", attributes: ["brightness": 181])
        #expect(formatter.attributeValueParts(light, attribute: "brightness") == [
            ValuePart(type: .value, value: "71"),
            ValuePart(type: .unit, value: "%"),
        ])
        var german = formatter
        german.locale = FrontendLocale(language: "de")
        #expect(german.attributeValueParts(light, attribute: "brightness") == [
            ValuePart(type: .value, value: "71"),
            ValuePart(type: .literal, value: "\u{00A0}"),
            ValuePart(type: .unit, value: "%"),
        ])
    }

    @Test func mediaPlayerAttributes() {
        #expect(value("media_player.tv", ["volume_level": 0.42], "volume_level") == "42%")
        #expect(value("media_player.tv", ["media_duration": 3723], "media_duration") == "1:02:03")
        #expect(value("media_player.tv", ["media_duration": 215], "media_duration") == "03:35")
        // A fraction of a second makes the browser's duration format throw; it reads as a number.
        #expect(value("media_player.tv", ["media_duration": 215.5], "media_duration") == "215.5")
    }

    @Test func yearOfAnInputDatetimeHasNoThousandsSeparator() {
        #expect(value("input_datetime.wake", ["year": 2026], "year") == "2026")
        #expect(value("sensor.other", ["year": 2026], "year") == "2,026")
    }

    @Test func climateAndCoverAttributes() {
        #expect(value("climate.living_room", ["current_humidity": 45.5], "current_humidity") == "45.5%")
        #expect(value("climate.living_room", ["temperature": 21], "temperature") == "21\u{00A0}°C")
        #expect(value("climate.living_room", ["target_temp_high": 23.5], "target_temp_high") == "23.5\u{00A0}°C")
        #expect(value("cover.blind", ["current_tilt_position": 30], "current_tilt_position") == "30%")
        #expect(value("sun.sun", ["elevation": -12.34], "elevation") == "-12.34°")
        #expect(value("sensor.phone", ["battery_level": 80], "battery_level") == "80%")
    }

    @Test func numbersGetAtMostTwoDecimals() {
        #expect(value("sensor.other", ["ratio": 0.123456], "ratio") == "0.12")
        #expect(value("sensor.other", ["count": 1_234_567], "count") == "1,234,567")
    }

    @Test func weatherAttributes() {
        let attributes: [String: Any] = [
            "temperature": 21.5,
            "humidity": 60,
            "pressure": 1013,
            "wind_speed": 12.3,
            "visibility": 10,
            "precipitation": 1.5,
            "cloud_coverage": 80,
            "uv_index": 3,
            "wind_speed_unit": "m/s",
        ]
        #expect(value("weather.home", attributes, "temperature") == "21.5\u{00A0}°C")
        #expect(value("weather.home", attributes, "humidity") == "60%")
        #expect(value("weather.home", attributes, "pressure") == "1,013\u{00A0}hPa")
        #expect(value("weather.home", attributes, "wind_speed") == "12.3\u{00A0}m/s")
        #expect(value("weather.home", attributes, "visibility") == "10\u{00A0}km")
        #expect(value("weather.home", attributes, "precipitation") == "1.5\u{00A0}mm")
        #expect(value("weather.home", attributes, "cloud_coverage") == "80%")
        // An attribute with no rule and no measure of that name has no unit.
        #expect(value("weather.home", attributes, "uv_index") == "3")
    }

    @Test func weatherUnits() {
        let metric = TestFixtures.demoConfig
        let imperial = ServerConfiguration(
            timeZone: "America/New_York",
            unitSystem: ServerUnitSystem(units: ["length": "mi", "temperature": "°F", "pressure": "psi"])
        )
        #expect(WeatherUnit.getWeatherUnit(metric, [:], "visibility") == "km")
        #expect(WeatherUnit.getWeatherUnit(imperial, [:], "visibility") == "mi")
        #expect(WeatherUnit.getWeatherUnit(imperial, ["visibility_unit": "km"], "visibility") == "km")
        #expect(WeatherUnit.getWeatherUnit(metric, [:], "precipitation") == "mm")
        #expect(WeatherUnit.getWeatherUnit(imperial, [:], "precipitation") == "in")
        #expect(WeatherUnit.getWeatherUnit(metric, [:], "pressure") == "hPa")
        #expect(WeatherUnit.getWeatherUnit(imperial, [:], "pressure") == "inHg")
        #expect(WeatherUnit.getWeatherUnit(imperial, ["pressure_unit": "mbar"], "pressure") == "mbar")
        for measure in ["apparent_temperature", "dew_point", "temperature", "templow"] {
            #expect(WeatherUnit.getWeatherUnit(imperial, [:], measure) == "°F")
            #expect(WeatherUnit.getWeatherUnit(imperial, ["temperature_unit": "°C"], measure) == "°C")
        }
        #expect(WeatherUnit.getWeatherUnit(metric, [:], "wind_speed") == "km/h")
        #expect(WeatherUnit.getWeatherUnit(imperial, [:], "wind_gust_speed") == "mi/h")
        #expect(WeatherUnit.getWeatherUnit(imperial, ["wind_speed_unit": "kn"], "wind_gust_speed") == "kn")
        for measure in ["cloud_coverage", "humidity", "precipitation_probability"] {
            #expect(WeatherUnit.getWeatherUnit(metric, [:], measure) == "%")
        }
        // Anything else is looked up in the unit system by its own name.
        #expect(WeatherUnit.getWeatherUnit(metric, [:], "accumulated_precipitation") == "mm")
        #expect(WeatherUnit.getWeatherUnit(metric, [:], "uv_index") == "")
    }

    @Test func otherValueTypes() {
        #expect(value("sensor.other", ["flag": true], "flag") == "true")
        #expect(value("sensor.other", ["flag": false], "flag") == "false")
        #expect(value("sensor.other", [:], "missing") == "Unknown")
        #expect(value("sensor.other", ["list": ["a", "b"]], "list") == "a, b")
        #expect(value("sensor.other", ["list": [Any]()], "list") == "")
        #expect(value("sensor.other", ["list": [1, NSNull(), "x"] as [Any]], "list") == "1, Unknown, x")
        #expect(value("light.kitchen", ["rgb_color": [255, 128, 0]], "rgb_color") == "255, 128, 0")
        #expect(value("sensor.other", ["list": [["a": 1], 2] as [Any]], "list") == #"[{"a":1},2]"#)
        #expect(value("sensor.other", ["object": ["b": 2, "a": "x"] as [String: Any]], "object") == #"{"a":"x","b":2}"#)
    }

    @Test func dateStrings() {
        var formatter = formatter
        formatter.locale.timeZone = .server
        func value(_ string: String) -> String {
            formatter.attributeValueDisplay(
                DisplayEntity(entityId: "sensor.other", state: "on"),
                attribute: "when",
                value: string
            )
        }
        // A timestamp is a moment, shown in the user's time zone (Los Angeles here).
        #expect(value("2023-10-10T10:10:10+00:00") == "October 10, 2023 at 3:10:10 AM")
        #expect(value("2023-10-10 10:10:10+00:00") == "October 10, 2023 at 3:10:10 AM")
        // A date is a calendar day, the same everywhere.
        #expect(value("2023-10-10") == "October 10, 2023")
        // Something that only starts like a date is text.
        #expect(value("2023-10-10 or later") == "2023-10-10 or later")
        #expect(value("10/10/2023") == "10/10/2023")
    }

    @Test func deviceClassReadsItsTranslatedName() {
        var formatter = formatter
        formatter.localization = TestFixtures.localize([
            "component.sensor.entity_component.temperature.name": "Temperature",
        ])
        let sensor = DisplayEntity(entityId: "sensor.outside", state: "1", attributes: ["device_class": "temperature"])
        #expect(formatter.attributeValueDisplay(sensor, attribute: "device_class") == "Temperature")
        #expect(formatter.attributeValueDisplay(sensor, attribute: "device_class", value: "humidity") == "humidity")
    }

    @Test func attributeNames() {
        let sensor = DisplayEntity(entityId: "sensor.outside", state: "1")
        #expect(formatter.attributeNameDisplay(sensor, attribute: "friendly_name") == "Friendly name")
        #expect(formatter.attributeNameDisplay(sensor, attribute: "unit_of_measurement") == "Unit of measurement")
        #expect(formatter.attributeNameDisplay(sensor, attribute: "media_content_id") == "Media content ID")
        #expect(formatter.attributeNameDisplay(sensor, attribute: "ip_address") == "IP address")
        #expect(formatter.attributeNameDisplay(sensor, attribute: "mac") == "MAC")
        // Only whole words are abbreviations.
        #expect(formatter.attributeNameDisplay(sensor, attribute: "video_width") == "Video width")
        #expect(formatter.attributeNameDisplay(sensor, attribute: "machine") == "Machine")
    }

    @Test func supportsFeature() {
        #expect(UpdateDisplay.supportsFeature(["supported_features": 5], .progress))
        #expect(UpdateDisplay.supportsFeature(["supported_features": 5], .install))
        #expect(!UpdateDisplay.supportsFeature(["supported_features": 5], .backup))
        #expect(!UpdateDisplay.supportsFeature([:], .install))
    }

    @Test func groupMembers() {
        let group = DisplayEntity(
            entityId: "light.all",
            state: "on",
            attributes: ["entity_id": ["light.a", "switch.b"]]
        )
        #expect(GroupMembers.computeGroupMemberIds(group) == ["light.a", "switch.b"])
        let integrationGroup = DisplayEntity(
            entityId: "light.all",
            state: "on",
            attributes: ["entity_id": ["light.a"], "group_entities": ["light.c"]]
        )
        #expect(GroupMembers.computeGroupMemberIds(integrationGroup) == ["light.c"])
        #expect(GroupMembers.computeGroupMemberIds(DisplayEntity(entityId: "light.a", state: "on")) == nil)
        let entries = [
            "light.a": EntityRegistryDisplayEntry(translationKey: "lamp", platform: "hue"),
            "switch.b": EntityRegistryDisplayEntry(translationKey: "plug", platform: "hue"),
        ]
        #expect(GroupMembers.computeGroupMemberEntries(group) { entries[$0] } == [
            EntityRegistryDisplayEntry(translationKey: "lamp", platform: "hue"),
        ])
    }
}
