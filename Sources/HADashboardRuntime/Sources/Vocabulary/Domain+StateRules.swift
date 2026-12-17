/// What the frontend's rules for states say about each domain.
public extension Domain {
    /// The domain's state is the time something last happened (a button pressed, a scene set):
    /// the frontend's `TIMESTAMP_STATE_DOMAINS`.
    var stateIsTimestamp: Bool {
        switch self {
        case .aiTask, .button, .conversation, .event, .image, .infrared, .inputButton, .notify, .radioFrequency,
             .scene, .stt, .tag, .tts, .wakeWord, .dateTime:
            true
        default:
            false
        }
    }

    /// The theme has colours for the domain's states: the frontend's `STATE_COLORED_DOMAIN`.
    var hasStateColor: Bool {
        switch self {
        case .alarmControlPanel, .alert, .automation, .binarySensor, .calendar, .camera, .climate, .cover,
             .deviceTracker, .fan, .group, .humidifier, .inputBoolean, .lawnMower, .light, .lock, .mediaPlayer,
             .person, .plant, .remote, .schedule, .script, .siren, .sun, .switch, .timer, .timerList, .update,
             .vacuum, .valve, .waterHeater, .weather:
            true
        default:
            false
        }
    }
}
