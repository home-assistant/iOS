import Foundation

/// The kind of thing an entity is, which is the first part of its id (`light.ceiling` is a `light`).
///
/// Only the names live here, so that any module can say which domain it means. What the app knows
/// about each domain (its icon, how its states read, what tapping it does) is added in extensions
/// where that knowledge lives.
public enum Domain: String, CaseIterable {
    case automation
    case button
    case climate
    case cover
    case fan
    case inputBoolean = "input_boolean"
    case inputButton = "input_button"
    case light
    case lock
    case scene
    case script
    case `switch`
    case sensor
    case binarySensor = "binary_sensor"
    case zone
    case person
    case camera
    case todo
    case airQuality = "air_quality"
    case alarmControlPanel = "alarm_control_panel"
    case alert
    case assistSatellite = "assist_satellite"
    case calendar
    case conversation
    case date
    case dateTime = "datetime"
    case deviceTracker = "device_tracker"
    case event
    case geoLocation = "geo_location"
    case group
    case humidifier
    case image
    case inputDatetime = "input_datetime"
    case inputNumber = "input_number"
    case inputSelect = "input_select"
    case inputText = "input_text"
    case lawnMower = "lawn_mower"
    case mediaPlayer = "media_player"
    case notify
    case number
    case remote
    case schedule
    case select
    case siren
    case stt
    case sun
    case text
    case time
    case tts
    case update
    case vacuum
    case valve
    case wakeWord = "wake_word"
    case waterHeater = "water_heater"
    case weather
    case counter
    case timer
    case timerList = "timer_list"
    case aiTask = "ai_task"
    case configurator
    case imageProcessing = "image_processing"
    case infrared
    case plant
    case radioFrequency = "radio_frequency"
    case tag

    public init?(entityId: String) {
        let domainString = entityId.components(separatedBy: ".").first ?? ""
        self.init(rawValue: domainString)
    }

    public enum State: String, CaseIterable, Codable {
        case locked
        case unlocked
        case jammed
        case locking
        case unlocking

        case on
        case off

        case opening
        case closing
        case closed
        case open

        case unknown
        case unavailable

        /// A state this list does not name decodes as `unknown` rather than failing the payload.
        public init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            self = try State(rawValue: container.decode(String.self)) ?? .unknown
        }
    }
}
