import Foundation

/// The durations a timer can be started for with one tap: the presets the user saved in its
/// settings, as the frontend's `hui-timer-presets-card-feature` and `data/timer.ts` read and
/// write them.
public enum TimerPresets {
    /// The presets an entity's registry entry keeps under `options.timer.presets`, in seconds:
    /// whole, at least one, each once, in the order they were saved (`normalizeTimerPresets`).
    ///
    /// - Parameter entry: the entity's registry entry, as `config/entity_registry/get` gives it.
    public static func presets(entry: HADashboardValue?) -> [Int] {
        var seen = Set<Int>()
        return (entry?["options"]?["timer"]?["presets"]?.arrayValue ?? []).compactMap { preset -> Int? in
            guard let value = preset.doubleValue, value.isFinite else {
                return nil
            }
            let seconds = Int(value.rounded(.down))
            guard seconds > 0, seen.insert(seconds).inserted else {
                return nil
            }
            return seconds
        }
    }

    /// A preset as the feature writes it: `1:30:00` past an hour, `5:00` past a minute, and the
    /// seconds in words below that (`formatNumericDuration`).
    public static func label(seconds: Int, locale: Locale) -> String {
        let hours = seconds / 3600
        let minutes = seconds % 3600 / 60
        let rest = seconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, rest)
        }
        if minutes > 0 {
            return String(format: "%d:%02d", minutes, rest)
        }
        return Measurement(value: Double(rest), unit: UnitDuration.seconds)
            .formatted(.measurement(width: .wide, usage: .asProvided).locale(locale))
    }

    /// What `timer.start` is sent with to run the timer for a preset: its seconds.
    public static func data(seconds: Int) -> [String: HADashboardValue] {
        ["duration": .number(Double(seconds))]
    }
}
