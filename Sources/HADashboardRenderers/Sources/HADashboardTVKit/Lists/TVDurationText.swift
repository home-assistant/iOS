#if os(tvOS)
import Foundation

/// A length of time in words: "10 minutes".
enum TVDurationText {
    static func text(_ seconds: TimeInterval, locale: Locale) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        let formatter = DateComponentsFormatter()
        formatter.calendar = calendar
        formatter.unitsStyle = .full
        formatter.allowedUnits = [.hour, .minute, .second]
        return formatter.string(from: seconds) ?? TimerListTimer.remainingText(seconds)
    }
}
#endif
