/// What the bits of an entity's `supported_features` are called, by domain: the feature enums
/// the frontend's details read them from (`getFeatures`), each name written as the frontend
/// writes it there ("Clean spot").
///
/// Generated from the frontend's own enums. A domain that is not here has no names for its bits.
public enum EntityFeatureNames {
    /// The features of each domain, in the order the frontend declares them.
    static let features: [String: [(name: String, bit: Int)]] = [
        "ai_task": [
            ("Generate data", 1),
            ("Support attachments", 2),
            ("Generate image", 4),
            ("Evaluate", 8),
        ],
        "alarm_control_panel": [
            ("Arm home", 1),
            ("Arm away", 2),
            ("Arm night", 4),
            ("Trigger", 8),
            ("Arm custom bypass", 16),
            ("Arm vacation", 32),
        ],
        "assist_satellite": [
            ("Announce", 1),
        ],
        "calendar": [
            ("Create event", 1),
            ("Delete event", 2),
            ("Update event", 4),
        ],
        "camera": [
            ("On off", 1),
            ("Stream", 2),
        ],
        "climate": [
            ("Target temperature", 1),
            ("Target temperature range", 2),
            ("Target humidity", 4),
            ("Fan mode", 8),
            ("Preset mode", 16),
            ("Swing mode", 32),
            ("Aux heat", 64),
            ("Turn off", 128),
            ("Turn on", 256),
            ("Swing horizontal mode", 512),
        ],
        "conversation": [
            ("Control", 1),
        ],
        "cover": [
            ("Open", 1),
            ("Close", 2),
            ("Set position", 4),
            ("Stop", 8),
            ("Open tilt", 16),
            ("Close tilt", 32),
            ("Stop tilt", 64),
            ("Set tilt position", 128),
            ("Speed", 256),
        ],
        "fan": [
            ("Set speed", 1),
            ("Oscillate", 2),
            ("Direction", 4),
            ("Preset mode", 8),
            ("Turn off", 16),
            ("Turn on", 32),
        ],
        "humidifier": [
            ("Modes", 1),
        ],
        "lawn_mower": [
            ("Start mowing", 1),
            ("Pause", 2),
            ("Dock", 4),
            ("Stop", 8),
        ],
        "light": [
            ("Effect", 4),
            ("Flash", 8),
            ("Transition", 32),
        ],
        "lock": [
            ("Open", 1),
        ],
        "media_player": [
            ("Pause", 1),
            ("Seek", 2),
            ("Volume set", 4),
            ("Volume mute", 8),
            ("Previous track", 16),
            ("Next track", 32),
            ("Turn on", 128),
            ("Turn off", 256),
            ("Play media", 512),
            ("Volume step", 1024),
            ("Select source", 2048),
            ("Stop", 4096),
            ("Clear playlist", 8192),
            ("Play", 16384),
            ("Shuffle set", 32768),
            ("Select sound mode", 65536),
            ("Browse media", 131_072),
            ("Repeat set", 262_144),
            ("Grouping", 524_288),
            ("Media announce", 1_048_576),
            ("Media enqueue", 2_097_152),
            ("Search media", 4_194_304),
        ],
        "notify": [
            ("Title", 1),
        ],
        "remote": [
            ("Learn command", 1),
            ("Delete command", 2),
            ("Activity", 4),
        ],
        "siren": [
            ("Turn on", 1),
            ("Turn off", 2),
            ("Tones", 4),
            ("Volume set", 8),
            ("Duration", 16),
        ],
        "timer_list": [
            ("Create timer", 1),
            ("Pause timer", 2),
            ("Cancel timer", 4),
            ("Add time", 8),
            ("Remove timer", 16),
            ("Finish timer", 32),
        ],
        "todo": [
            ("Create todo item", 1),
            ("Delete todo item", 2),
            ("Update todo item", 4),
            ("Move todo item", 8),
            ("Set due date on item", 16),
            ("Set due datetime on item", 32),
            ("Set description on item", 64),
        ],
        "update": [
            ("Install", 1),
            ("Specific version", 2),
            ("Progress", 4),
            ("Backup", 8),
            ("Release notes", 16),
        ],
        "vacuum": [
            ("Turn on", 1),
            ("Turn off", 2),
            ("Pause", 4),
            ("Stop", 8),
            ("Return home", 16),
            ("Fan speed", 32),
            ("Status", 128),
            ("Send command", 256),
            ("Locate", 512),
            ("Clean spot", 1024),
            ("Map", 2048),
            ("State", 4096),
            ("Start", 8192),
            ("Clean area", 16384),
        ],
        "valve": [
            ("Open", 1),
            ("Close", 2),
            ("Set position", 4),
            ("Stop", 8),
        ],
        "water_heater": [
            ("Target temperature", 1),
            ("Operation mode", 2),
            ("Away mode", 4),
            ("On off", 8),
        ],
        "weather": [
            ("Forecast daily", 1),
            ("Forecast hourly", 2),
            ("Forecast twice daily", 4),
        ],
    ]

    /// The names of the features an entity of a domain supports, in the frontend's order.
    /// `nil` for a domain whose features have no names.
    public static func names(domain: String, supportedFeatures: Int) -> [String]? {
        features[domain].map { features in
            features.filter { supportedFeatures & $0.bit != 0 }.map(\.name)
        }
    }
}
