import Foundation
import HAEntityDisplay
import Testing

/// Pins the raw value of every case of every vocabulary. The raw values are what the server
/// stores, what entities report and what dashboards are configured with, so none may change by
/// accident, and a case added to an enum has to be added here.
struct VocabularyRawValueTests {
    private func expectRawValues<Vocabulary: CaseIterable & RawRepresentable>(
        _ type: Vocabulary.Type,
        _ expected: [(Vocabulary, Vocabulary.RawValue)],
        sourceLocation: SourceLocation = #_sourceLocation
    ) where Vocabulary: Equatable, Vocabulary.RawValue: Equatable {
        #expect(Array(type.allCases) == expected.map(\.0), sourceLocation: sourceLocation)
        for (value, rawValue) in expected {
            #expect(value.rawValue == rawValue, sourceLocation: sourceLocation)
        }
    }

    @Test func frontendNumberFormat() {
        expectRawValues(FrontendNumberFormat.self, [
            (.language, "language"),
            (.system, "system"),
            (.commaDecimal, "comma_decimal"),
            (.decimalComma, "decimal_comma"),
            (.quoteDecimal, "quote_decimal"),
            (.spaceComma, "space_comma"),
            (.none, "none"),
            (.unknown, "unknown"),
        ])
    }

    @Test func frontendTimeFormat() {
        expectRawValues(FrontendTimeFormat.self, [
            (.language, "language"),
            (.system, "system"),
            (.amPm, "12"),
            (.twentyFour, "24"),
            (.unknown, "unknown"),
        ])
    }

    @Test func frontendDateFormat() {
        expectRawValues(FrontendDateFormat.self, [
            (.language, "language"),
            (.system, "system"),
            (.dmy, "DMY"),
            (.mdy, "MDY"),
            (.ymd, "YMD"),
            (.unknown, "unknown"),
        ])
    }

    @Test func frontendTimeZone() {
        expectRawValues(FrontendTimeZone.self, [
            (.local, "local"),
            (.server, "server"),
            (.unknown, "unknown"),
        ])
    }

    @Test func frontendFirstWeekday() {
        expectRawValues(FrontendFirstWeekday.self, [
            (.language, "language"),
            (.monday, "monday"),
            (.tuesday, "tuesday"),
            (.wednesday, "wednesday"),
            (.thursday, "thursday"),
            (.friday, "friday"),
            (.saturday, "saturday"),
            (.sunday, "sunday"),
            (.unknown, "unknown"),
        ])
    }

    @Test func frontendLocaleKey() {
        expectRawValues(FrontendLocaleKey.self, [
            (.language, "language"),
            (.numberFormat, "number_format"),
            (.timeFormat, "time_format"),
            (.dateFormat, "date_format"),
            (.timeZone, "time_zone"),
            (.firstWeekday, "first_weekday"),
        ])
    }

    @Test func unitSystemMeasure() {
        expectRawValues(UnitSystemMeasure.self, [
            (.length, "length"),
            (.accumulatedPrecipitation, "accumulated_precipitation"),
            (.area, "area"),
            (.mass, "mass"),
            (.pressure, "pressure"),
            (.temperature, "temperature"),
            (.volume, "volume"),
            (.windSpeed, "wind_speed"),
        ])
    }

    @Test func entityDomain() {
        expectRawValues(EntityDomain.self, [
            (.aiTask, "ai_task"),
            (.button, "button"),
            (.calendar, "calendar"),
            (.climate, "climate"),
            (.conversation, "conversation"),
            (.counter, "counter"),
            (.cover, "cover"),
            (.date, "date"),
            (.datetime, "datetime"),
            (.event, "event"),
            (.fan, "fan"),
            (.humidifier, "humidifier"),
            (.image, "image"),
            (.infrared, "infrared"),
            (.inputButton, "input_button"),
            (.inputDatetime, "input_datetime"),
            (.inputNumber, "input_number"),
            (.light, "light"),
            (.mediaPlayer, "media_player"),
            (.notify, "notify"),
            (.number, "number"),
            (.radioFrequency, "radio_frequency"),
            (.scene, "scene"),
            (.sensor, "sensor"),
            (.stt, "stt"),
            (.sun, "sun"),
            (.tag, "tag"),
            (.time, "time"),
            (.timer, "timer"),
            (.tts, "tts"),
            (.update, "update"),
            (.valve, "valve"),
            (.wakeWord, "wake_word"),
            (.weather, "weather"),
        ])
    }

    @Test func knownEntityState() {
        expectRawValues(KnownEntityState.self, [
            (.unavailable, "unavailable"),
            (.unknown, "unknown"),
            (.on, "on"),
            (.off, "off"),
            (.idle, "idle"),
            (.active, "active"),
            (.paused, "paused"),
        ])
    }

    @Test func sensorNumericDeviceClass() {
        expectRawValues(SensorNumericDeviceClass.self, [
            (.absoluteHumidity, "absolute_humidity"),
            (.apparentPower, "apparent_power"),
            (.aqi, "aqi"),
            (.area, "area"),
            (.atmosphericPressure, "atmospheric_pressure"),
            (.battery, "battery"),
            (.bloodGlucoseConcentration, "blood_glucose_concentration"),
            (.carbonDioxide, "carbon_dioxide"),
            (.carbonMonoxide, "carbon_monoxide"),
            (.conductivity, "conductivity"),
            (.current, "current"),
            (.dataRate, "data_rate"),
            (.dataSize, "data_size"),
            (.distance, "distance"),
            (.duration, "duration"),
            (.energy, "energy"),
            (.energyDistance, "energy_distance"),
            (.energyStorage, "energy_storage"),
            (.frequency, "frequency"),
            (.gas, "gas"),
            (.humidity, "humidity"),
            (.illuminance, "illuminance"),
            (.irradiance, "irradiance"),
            (.moisture, "moisture"),
            (.monetary, "monetary"),
            (.nitrogenDioxide, "nitrogen_dioxide"),
            (.nitrogenMonoxide, "nitrogen_monoxide"),
            (.nitrousOxide, "nitrous_oxide"),
            (.ozone, "ozone"),
            (.ph, "ph"),
            (.pm1, "pm1"),
            (.pm10, "pm10"),
            (.pm25, "pm25"),
            (.pm4, "pm4"),
            (.power, "power"),
            (.powerFactor, "power_factor"),
            (.precipitation, "precipitation"),
            (.precipitationIntensity, "precipitation_intensity"),
            (.pressure, "pressure"),
            (.radon, "radon"),
            (.reactiveEnergy, "reactive_energy"),
            (.reactivePower, "reactive_power"),
            (.signalStrength, "signal_strength"),
            (.soundPressure, "sound_pressure"),
            (.speed, "speed"),
            (.sulphurDioxide, "sulphur_dioxide"),
            (.temperature, "temperature"),
            (.temperatureDelta, "temperature_delta"),
            (.volatileOrganicCompounds, "volatile_organic_compounds"),
            (.volatileOrganicCompoundsParts, "volatile_organic_compounds_parts"),
            (.voltage, "voltage"),
            (.volume, "volume"),
            (.volumeFlowRate, "volume_flow_rate"),
            (.volumeStorage, "volume_storage"),
            (.water, "water"),
            (.weight, "weight"),
            (.windDirection, "wind_direction"),
            (.windSpeed, "wind_speed"),
        ])
    }

    @Test func sensorTimestampDeviceClass() {
        expectRawValues(SensorTimestampDeviceClass.self, [
            (.timestamp, "timestamp"),
            (.uptime, "uptime"),
        ])
    }

    @Test func durationUnit() {
        expectRawValues(DurationUnit.self, [
            (.minutes, "min"),
            (.hours, "h"),
            (.days, "d"),
        ])
    }

    @Test func displayUnit() {
        expectRawValues(DisplayUnit.self, [
            (.percent, "%"),
            (.degree, "°"),
            (.mired, "mired"),
            (.kelvin, "K"),
            (.kilometers, "km"),
            (.millimeters, "mm"),
            (.inches, "in"),
            (.hectopascals, "hPa"),
            (.inchesOfMercury, "inHg"),
        ])
    }

    @Test func blankBeforePercentLanguage() {
        expectRawValues(BlankBeforePercentLanguage.self, [
            (.czech, "cs"),
            (.german, "de"),
            (.finnish, "fi"),
            (.french, "fr"),
            (.slovak, "sk"),
            (.swedish, "sv"),
        ])
    }

    @Test func valuePartType() {
        expectRawValues(ValuePartType.self, [
            (.value, "value"),
            (.literal, "literal"),
            (.unit, "unit"),
        ])
    }

    @Test func unitPosition() {
        expectRawValues(UnitPosition.self, [
            (.before, "before"),
            (.after, "after"),
        ])
    }

    @Test func numberPartType() {
        expectRawValues(NumberPartType.self, [
            (.integer, "integer"),
            (.group, "group"),
            (.decimal, "decimal"),
            (.fraction, "fraction"),
            (.minusSign, "minusSign"),
            (.plusSign, "plusSign"),
            (.currency, "currency"),
            (.percentSign, "percentSign"),
            (.infinity, "infinity"),
            (.nan, "nan"),
            (.literal, "literal"),
        ])
    }

    @Test func numberStyle() {
        expectRawValues(NumberStyle.self, [
            (.decimal, "decimal"),
            (.currency, "currency"),
        ])
    }

    @Test func entityNameType() {
        expectRawValues(EntityNameType.self, [
            (.device, "device"),
            (.parentDevice, "parent_device"),
            (.area, "area"),
            (.floor, "floor"),
        ])
    }

    @Test func frontendStringKey() {
        expectRawValues(FrontendStringKey.self, [
            (.stateDefaultUnknown, "state.default.unknown"),
            (.stateDefaultUnavailable, "state.default.unavailable"),
            (.updatePreparing, "ui.card.update.preparing"),
            (.updateInstalling, "ui.card.update.installing"),
            (.updateInstallingWithProgress, "ui.card.update.installing_with_progress"),
            (.attributeNameAssumedState, "ui.components.attributes.names.assumed_state"),
            (.attributeNameAttribution, "ui.components.attributes.names.attribution"),
            (.attributeNameDeviceClass, "ui.components.attributes.names.device_class"),
            (.attributeNameEntityPicture, "ui.components.attributes.names.entity_picture"),
            (.attributeNameFriendlyName, "ui.components.attributes.names.friendly_name"),
            (.attributeNameIcon, "ui.components.attributes.names.icon"),
            (.attributeNameSupportedFeatures, "ui.components.attributes.names.supported_features"),
            (.attributeNameUnitOfMeasurement, "ui.components.attributes.names.unit_of_measurement"),
            (.timestampInvalid, "ui.panel.lovelace.components.timestamp-display.invalid"),
            (.timestampInvalidFormat, "ui.panel.lovelace.components.timestamp-display.invalid_format"),
        ])
    }

    @Test func stateContentKey() {
        expectRawValues(StateContentKey.self, [
            (.state, "state"),
            (.name, "name"),
            (.entityId, "entity-id"),
            (.deviceName, "device_name"),
            (.parentDeviceName, "parent_device_name"),
            (.areaName, "area_name"),
            (.floorName, "floor_name"),
            (.lastChanged, "last_changed"),
            (.lastUpdated, "last_updated"),
            (.lastChangedLegacy, "last-changed"),
            (.lastUpdatedLegacy, "last-updated"),
            (.lastTriggered, "last_triggered"),
            (.remainingTime, "remaining_time"),
            (.installStatus, "install_status"),
            (.timestamp, "timestamp"),
        ])
    }

    @Test func timestampRenderingType() {
        expectRawValues(TimestampRenderingType.self, [
            (.relative, "relative"),
            (.total, "total"),
            (.date, "date"),
            (.time, "time"),
            (.datetime, "datetime"),
            (.unknown, "unknown"),
        ])
    }

    @Test func timestampRenderingStyle() {
        expectRawValues(TimestampRenderingStyle.self, [
            (.short, "short"),
            (.long, "long"),
        ])
    }

    @Test func relativeTimeUnit() {
        expectRawValues(RelativeTimeUnit.self, [
            (.second, "second"),
            (.minute, "minute"),
            (.hour, "hour"),
            (.day, "day"),
            (.week, "week"),
            (.month, "month"),
            (.quarter, "quarter"),
            (.year, "year"),
        ])
    }

    @Test func relativeTimeStyle() {
        expectRawValues(RelativeTimeStyle.self, [
            (.long, "long"),
            (.short, "short"),
            (.narrow, "narrow"),
        ])
    }

    @Test func entityAttributeName() {
        expectRawValues(EntityAttributeName.self, [
            (.deviceClass, "device_class"),
            (.stateClass, "state_class"),
            (.supportedFeatures, "supported_features"),
            (.unitOfMeasurement, "unit_of_measurement"),
            (.step, "step"),
            (.temperature, "temperature"),
            (.currentTemperature, "current_temperature"),
            (.targetTemperature, "target_temperature"),
            (.targetTempTemp, "target_temp_temp"),
            (.targetTempHigh, "target_temp_high"),
            (.targetTempLow, "target_temp_low"),
            (.targetTempStep, "target_temp_step"),
            (.minTemp, "min_temp"),
            (.maxTemp, "max_temp"),
            (.humidity, "humidity"),
            (.currentHumidity, "current_humidity"),
            (.targetHumidityLow, "target_humidity_low"),
            (.targetHumidityHigh, "target_humidity_high"),
            (.targetHumidityStep, "target_humidity_step"),
            (.minHumidity, "min_humidity"),
            (.maxHumidity, "max_humidity"),
            (.currentPosition, "current_position"),
            (.currentTiltPosition, "current_tilt_position"),
            (.percentage, "percentage"),
            (.brightness, "brightness"),
            (.colorTemp, "color_temp"),
            (.maxMireds, "max_mireds"),
            (.minMireds, "min_mireds"),
            (.colorTempKelvin, "color_temp_kelvin"),
            (.minColorTempKelvin, "min_color_temp_kelvin"),
            (.maxColorTempKelvin, "max_color_temp_kelvin"),
            (.azimuth, "azimuth"),
            (.elevation, "elevation"),
            (.nextDawn, "next_dawn"),
            (.nextDusk, "next_dusk"),
            (.nextMidnight, "next_midnight"),
            (.nextNoon, "next_noon"),
            (.nextRising, "next_rising"),
            (.nextSetting, "next_setting"),
            (.batteryLevel, "battery_level"),
            (.volumeLevel, "volume_level"),
            (.mediaDuration, "media_duration"),
            (.year, "year"),
            (.timestamp, "timestamp"),
            (.entityId, "entity_id"),
            (.groupEntities, "group_entities"),
            (.inProgress, "in_progress"),
            (.updatePercentage, "update_percentage"),
            (.displayPrecision, "display_precision"),
            (.latestVersion, "latest_version"),
            (.skippedVersion, "skipped_version"),
            (.remaining, "remaining"),
            (.finishesAt, "finishes_at"),
            (.startTime, "start_time"),
            (.endTime, "end_time"),
            (.lastTriggered, "last_triggered"),
            (.visibility, "visibility"),
            (.precipitation, "precipitation"),
            (.pressure, "pressure"),
            (.apparentTemperature, "apparent_temperature"),
            (.dewPoint, "dew_point"),
            (.templow, "templow"),
            (.windGustSpeed, "wind_gust_speed"),
            (.windSpeed, "wind_speed"),
            (.cloudCoverage, "cloud_coverage"),
            (.precipitationProbability, "precipitation_probability"),
            (.visibilityUnit, "visibility_unit"),
            (.precipitationUnit, "precipitation_unit"),
            (.pressureUnit, "pressure_unit"),
            (.temperatureUnit, "temperature_unit"),
            (.windSpeedUnit, "wind_speed_unit"),
        ])
    }

    @Test func updateEntityFeature() {
        expectRawValues(UpdateEntityFeature.self, [
            (.install, 1),
            (.specificVersion, 2),
            (.progress, 4),
            (.backup, 8),
            (.releaseNotes, 16),
        ])
    }

    /// The English text of each of the frontend's own strings, from its `src/translations/en.json`.
    @Test func frontendStringKeyEnglishDefaults() {
        let expected: [(FrontendStringKey, String)] = [
            (.stateDefaultUnknown, "Unknown"),
            (.stateDefaultUnavailable, "Unavailable"),
            (.updatePreparing, "Preparing"),
            (.updateInstalling, "Installing"),
            (.updateInstallingWithProgress, "Installing ({progress}%)"),
            (.attributeNameAssumedState, "Assumed state"),
            (.attributeNameAttribution, "Attribution"),
            (.attributeNameDeviceClass, "Device class"),
            (.attributeNameEntityPicture, "Entity picture"),
            (.attributeNameFriendlyName, "Friendly name"),
            (.attributeNameIcon, "Icon"),
            (.attributeNameSupportedFeatures, "Supported features"),
            (.attributeNameUnitOfMeasurement, "Unit of measurement"),
            (.timestampInvalid, "Invalid timestamp"),
            (.timestampInvalidFormat, "Invalid display format"),
        ]
        #expect(FrontendStringKey.allCases == expected.map(\.0))
        for (key, text) in expected {
            #expect(key.englishDefault == text)
        }
    }

    @Test func entityDomainGroups() {
        #expect(EntityDomain.numerical.map(\.rawValue) == ["counter", "input_number", "number"])
        #expect(EntityDomain.dateTime.map(\.rawValue) == ["date", "input_datetime", "time"])
        #expect(EntityDomain.timestampState.map(\.rawValue) == [
            "ai_task",
            "button",
            "conversation",
            "event",
            "image",
            "infrared",
            "input_button",
            "notify",
            "radio_frequency",
            "scene",
            "stt",
            "tag",
            "tts",
            "wake_word",
            "datetime",
        ])
    }

    @Test(arguments: [
        ("sensor.temperature", "sensor"),
        ("input_number.volume", "input_number"),
        ("light.living.room", "light"),
        ("no_dot", ""),
        ("", ""),
    ])
    func domainOfEntityId(entityId: String, domain: String) {
        #expect(EntityDomain.domain(ofEntityId: entityId) == domain)
        #expect(DisplayEntity(entityId: entityId, state: "").domain == domain)
    }

    @Test func unknownValuesMapToTheUnknownCase() {
        #expect(FrontendNumberFormat(serverValue: "comma_decimal") == .commaDecimal)
        #expect(FrontendNumberFormat(serverValue: "roman") == .unknown)
        #expect(FrontendTimeFormat(serverValue: "12") == .amPm)
        #expect(FrontendTimeFormat(serverValue: "13") == .unknown)
        #expect(FrontendDateFormat(serverValue: "YMD") == .ymd)
        #expect(FrontendDateFormat(serverValue: "YDM") == .unknown)
        #expect(FrontendTimeZone(serverValue: "server") == .server)
        #expect(FrontendTimeZone(serverValue: "mars") == .unknown)
        #expect(FrontendFirstWeekday(serverValue: "saturday") == .saturday)
        #expect(FrontendFirstWeekday(serverValue: "someday") == .unknown)
        #expect(TimestampRenderingType(configValue: "total") == .total)
        #expect(TimestampRenderingType(configValue: "fuzzy") == .unknown)
    }
}
