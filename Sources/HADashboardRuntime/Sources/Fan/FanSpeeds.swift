import Foundation

/// The speeds of a fan and how they map onto its percentage: the frontend's helpers in
/// `data/fan.ts`.
///
/// A fan says how far apart its speeds are (`percentage_step`). With few enough of them each gets
/// a button; with more, a slider.
public enum FanSpeeds {
    /// A fan with up to this many speeds, off included, shows buttons.
    public static let maximumCountForButtons = 6
    /// A fan with more speeds than this, off included, has no discrete speeds at all.
    public static let maximumCountForDiscreteSpeeds = 11

    /// How many speeds a fan has, off included: `computeFanSpeedCount`.
    public static func count(step: Double?) -> Int {
        Int((100 / (step ?? 1)).rounded()) + 1
    }

    /// The fan's speeds, slowest first, or `nil` for a fan with too many to tell apart:
    /// `computeFanSpeeds`.
    public static func speeds(step: Double?) -> [FanSpeed]? {
        let count = count(step: step)
        guard count <= maximumCountForDiscreteSpeeds else {
            return nil
        }
        switch count {
        case 2: return [.off, .on]
        case 3: return [.off, .low, .high]
        case 4: return [.off, .low, .medium, .high]
        default: return [.off] + (1 ..< max(count, 1)).map(FanSpeed.numbered)
        }
    }

    /// Whether the fan's speeds are shown as buttons rather than on a slider:
    /// `computeDefaultFanSpeedStyle`.
    public static func showsButtons(step: Double?) -> Bool {
        count(step: step) <= maximumCountForButtons
    }

    /// The speed a percentage is: `fanPercentageToSpeed`.
    public static func speed(forPercentage percentage: Double, step: Double?) -> FanSpeed {
        let index = Int((percentage / (step ?? 1)).rounded())
        guard let speeds = speeds(step: step), speeds.indices.contains(index) else {
            return .off
        }
        return speeds[index]
    }

    /// The percentage a speed is set with: `fanSpeedToPercentage`.
    public static func percentage(for speed: FanSpeed, step: Double?) -> Double {
        guard let index = speeds(step: step)?.firstIndex(of: speed) else {
            return 0
        }
        return (Double(index) * (step ?? 1)).rounded(.down)
    }

    /// The icon of a speed's button: `computeFanSpeedIcon`. A numbered speed has none: its number
    /// is its label.
    public static func icon(for speed: FanSpeed, step: Double?) -> MaterialDesignIcons? {
        switch speed {
        case .on:
            return .fanIcon
        case .off:
            return .fanOffIcon
        case .numbered:
            return nil
        case .low, .medium, .high:
            let icons: [MaterialDesignIcons] = [.fanSpeed1Icon, .fanSpeed2Icon, .fanSpeed3Icon]
            let index = (speeds(step: step)?.firstIndex(of: speed) ?? 1) - 1
            return icons.indices.contains(index) ? icons[index] : nil
        }
    }
}
