import Foundation

/// The entity domains the ported code has a rule for. Any other domain reads through the general
/// rules, so an entity's domain stays a plain string everywhere else.
public enum EntityDomain: String, CaseIterable, Hashable, Sendable {
    case aiTask = "ai_task"
    case button
    case calendar
    case climate
    case conversation
    case counter
    case cover
    case date
    case datetime
    case event
    case fan
    case humidifier
    case image
    case infrared
    case inputButton = "input_button"
    case inputDatetime = "input_datetime"
    case inputNumber = "input_number"
    case light
    case mediaPlayer = "media_player"
    case notify
    case number
    case radioFrequency = "radio_frequency"
    case scene
    case sensor
    case stt
    case sun
    case tag
    case time
    case timer
    case tts
    case update
    case valve
    case wakeWord = "wake_word"
    case weather

    /// Domains whose state is always a number, the frontend's `NUMERICAL_DOMAINS`
    /// (`compute_state_display.ts`).
    public static let numerical: [EntityDomain] = [.counter, .inputNumber, .number]

    /// Domains whose state is a date and/or time with no time zone, the frontend's
    /// `DATE_TIME_DOMAINS` (`compute_state_display.ts`).
    public static let dateTime: [EntityDomain] = [.date, .inputDatetime, .time]

    /// Domains whose state is the moment something last happened, the frontend's
    /// `TIMESTAMP_STATE_DOMAINS` (`src/common/const.ts`).
    public static let timestampState: [EntityDomain] = [
        .aiTask,
        .button,
        .conversation,
        .event,
        .image,
        .infrared,
        .inputButton,
        .notify,
        .radioFrequency,
        .scene,
        .stt,
        .tag,
        .tts,
        .wakeWord,
        .datetime,
    ]

    /// The part of an entity id before the dot, the frontend's `computeDomain`. An id with no dot
    /// has an empty domain, as `substring(0, indexOf("."))` leaves it.
    public static func domain(ofEntityId entityId: String) -> String {
        guard let dot = entityId.firstIndex(of: ".") else { return "" }
        return String(entityId[..<dot])
    }
}
