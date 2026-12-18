import HAVocabulary

/// The kinds of entity whose `supported_features` bits HAVocabulary spells out.
enum FeatureKind: String, CaseIterable, Identifiable {
    case calendar
    case climate
    case cover
    case fan
    case humidifier
    case lawnMower = "lawn_mower"
    case light
    case mediaPlayer = "media_player"
    case todo
    case vacuum
    case valve
    case waterHeater = "water_heater"

    var id: String {
        rawValue
    }

    /// The kind of a domain's entities, or `nil` for a domain without feature flags.
    init?(domain: Domain) {
        guard let kind = Self.allCases.first(where: { $0.domain == domain }) else {
            return nil
        }
        self = kind
    }

    var domain: Domain {
        switch self {
        case .calendar: return .calendar
        case .climate: return .climate
        case .cover: return .cover
        case .fan: return .fan
        case .humidifier: return .humidifier
        case .lawnMower: return .lawnMower
        case .light: return .light
        case .mediaPlayer: return .mediaPlayer
        case .todo: return .todo
        case .vacuum: return .vacuum
        case .valve: return .valve
        case .waterHeater: return .waterHeater
        }
    }

    var flags: [FeatureFlag] {
        switch self {
        case .calendar: return Self.flags(CalendarEntityFeature.self) { $0.isSupported(by: $1) }
        case .climate: return Self.climateFlags
        case .cover: return Self.flags(CoverFeature.self) { $0.isSupported(by: $1) }
        case .fan: return Self.flags(FanFeature.self) { $0.isSupported(by: $1) }
        case .humidifier: return Self.flags(HumidifierFeature.self) { $0.isSupported(by: $1) }
        case .lawnMower: return Self.flags(LawnMowerFeature.self) { $0.isSupported(by: $1) }
        case .light: return Self.flags(LightFeature.self) { $0.isSupported(by: $1) }
        case .mediaPlayer: return Self.flags(MediaPlayerFeature.self) { $0.isSupported(by: $1) }
        case .todo: return Self.flags(TodoListFeature.self) { $0.isSupported(by: $1) }
        case .vacuum: return Self.flags(VacuumFeature.self) { $0.isSupported(by: $1) }
        case .valve: return Self.flags(ValveFeature.self) { $0.isSupported(by: $1) }
        case .waterHeater: return Self.flags(WaterHeaterFeature.self) { $0.isSupported(by: $1) }
        }
    }

    private static func flags<Feature: CaseIterable & RawRepresentable>(
        _: Feature.Type,
        isSupported: @escaping (Feature, Int) -> Bool
    ) -> [FeatureFlag] where Feature.RawValue == Int {
        Feature.allCases.map { feature in
            FeatureFlag(name: "\(feature)", bit: feature.rawValue) { isSupported(feature, $0) }
        }
    }

    /// The climate flags are an option set rather than an enum, so they are listed one by one.
    private static var climateFlags: [FeatureFlag] {
        let flags: [(String, ClimateEntityFeature)] = [
            ("targetTemperature", .targetTemperature),
            ("targetTemperatureRange", .targetTemperatureRange),
            ("targetHumidity", .targetHumidity),
            ("fanMode", .fanMode),
            ("presetMode", .presetMode),
            ("swingMode", .swingMode),
            ("auxHeat", .auxHeat),
            ("turnOff", .turnOff),
            ("turnOn", .turnOn),
            ("swingHorizontalMode", .swingHorizontalMode),
        ]
        return flags.map { name, feature in
            FeatureFlag(name: name, bit: feature.rawValue) { ClimateEntityFeature(rawValue: $0).contains(feature) }
        }
    }
}
