import Foundation

/// The fields of a date to write, the subset of `Intl.DateTimeFormatOptions` the frontend's date
/// and time formats use.
struct IntlDateTimeFormatOptions: Hashable {
    /// How a field that can be a word is written.
    enum Text: Hashable {
        case long
        case short
    }

    /// How a field that is a number is written.
    enum Digits: Hashable {
        case numeric
        case twoDigit
    }

    enum Month: Hashable {
        case long
        case short
        case numeric
        case twoDigit
    }

    /// `hourCycle`, of which the frontend only uses the two that start a day at 12 AM or at 0.
    enum HourCycle: Hashable {
        case h12
        case h23
    }

    var weekday: Text?
    var year = false
    var month: Month?
    var day: Digits?
    var hour: Digits?
    /// The frontend always writes minutes and seconds with two digits.
    var minute = false
    var second = false
    var fractionalSecondDigits: Int?
    /// `nil` leaves the choice between a 12 and a 24 hour clock to the locale.
    var hourCycle: HourCycle?

    /// The ICU skeleton asking for these fields, which is what browsers hand to ICU's pattern
    /// generator too.
    var skeleton: String {
        var skeleton = ""
        switch weekday {
        case .long: skeleton += "EEEE"
        case .short: skeleton += "EEE"
        case nil: break
        }
        if year {
            skeleton += "y"
        }
        switch month {
        case .long: skeleton += "MMMM"
        case .short: skeleton += "MMM"
        case .numeric: skeleton += "M"
        case .twoDigit: skeleton += "MM"
        case nil: break
        }
        switch day {
        case .numeric: skeleton += "d"
        case .twoDigit: skeleton += "dd"
        case nil: break
        }
        if let hour {
            skeleton += String(repeating: hourSymbol, count: hour == .twoDigit ? 2 : 1)
        }
        if minute {
            skeleton += "mm"
        }
        if second {
            skeleton += "ss"
        }
        if let fractionalSecondDigits {
            skeleton += String(repeating: "S", count: fractionalSecondDigits)
        }
        return skeleton
    }

    /// The pattern letter of the hour: `h` counts 1 to 12, `H` 0 to 23, and `j` is whichever the
    /// locale prefers.
    var hourSymbol: Character {
        switch hourCycle {
        case .h12: return "h"
        case .h23: return "H"
        case nil: return "j"
        }
    }
}
