import Foundation

/// `new Date(string)` for the date strings Home Assistant produces.
///
/// The rules are those of the ISO format in the JavaScript specification: a date alone is midnight
/// UTC, and a date with a time but no offset is in the device's time zone. Anything else is an
/// invalid date, `nil` here. Browsers also accept looser, non-standard strings ("January 1, 2020"),
/// which servers do not send and this does not read.
enum JSDate {
    static func parse(_ string: String, localTimeZone: TimeZone) -> Date? {
        var scanner = Scanner(Array(string.utf8))
        guard var components = scanner.date() else { return nil }

        var timeZone = TimeZone(secondsFromGMT: 0)
        var extra: TimeInterval = 0

        if !scanner.isAtEnd {
            guard scanner.skip("T") || scanner.skip("t") || scanner.skip(" "), let time = scanner.time() else {
                return nil
            }
            components.hour = time.hour
            components.minute = time.minute
            components.second = time.second
            extra = time.extra
            guard let offset = scanner.offset(localTimeZone: localTimeZone) else { return nil }
            timeZone = offset
        }

        guard scanner.isAtEnd, let timeZone else { return nil }
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        // A calendar would quietly turn February 30 into March 2.
        guard components.isValidDate(in: calendar), let date = calendar.date(from: components) else {
            return nil
        }
        return date.addingTimeInterval(extra)
    }

    /// The time of day of a date string, and what it adds beyond whole seconds of that day.
    private struct Time {
        var hour = 0
        var minute = 0
        var second = 0
        /// The milliseconds, and a whole day for 24:00:00, as seconds.
        var extra: TimeInterval = 0
    }

    private struct Scanner {
        private let bytes: [UInt8]
        private var index = 0

        init(_ bytes: [UInt8]) {
            self.bytes = bytes
        }

        var isAtEnd: Bool {
            index == bytes.count
        }

        mutating func skip(_ character: Character) -> Bool {
            guard index < bytes.count, let ascii = character.asciiValue, bytes[index] == ascii else {
                return false
            }
            index += 1
            return true
        }

        /// `YYYY`, `YYYY-MM` or `YYYY-MM-DD`, at midnight.
        mutating func date() -> DateComponents? {
            guard let year = digits(4) else { return nil }
            var month = 1
            var day = 1
            if skip("-") {
                guard let value = digits(2), (1 ... 12).contains(value) else { return nil }
                month = value
                if skip("-") {
                    guard let value = digits(2) else { return nil }
                    day = value
                }
            }
            return DateComponents(year: year, month: month, day: day, hour: 0, minute: 0, second: 0)
        }

        /// `HH:mm`, `HH:mm:ss` or `HH:mm:ss.sss`.
        mutating func time() -> Time? {
            guard let hour = digits(2), skip(":"), let minute = digits(2) else { return nil }
            var time = Time(hour: hour, minute: minute)
            if skip(":") {
                guard let second = digits(2) else { return nil }
                time.second = second
                if skip(".") || skip(",") {
                    // Milliseconds are as fine as a JavaScript date gets; further digits are dropped.
                    guard let milliseconds = milliseconds() else { return nil }
                    time.extra = Double(milliseconds) / 1000
                }
            }
            // 24:00:00 is the end of the day, and the only time past 23:59:59.
            if time.hour == 24, time.minute == 0, time.second == 0, time.extra == 0 {
                return Time(extra: 86400)
            }
            guard time.hour < 24, time.minute < 60, time.second < 60 else { return nil }
            return time
        }

        /// What follows a time: nothing for the device's time zone, `Z` for UTC, or `+HH:mm`,
        /// `+HHmm` or `+HH`. `nil` for anything else.
        mutating func offset(localTimeZone: TimeZone) -> TimeZone? {
            if isAtEnd {
                return localTimeZone
            }
            if skip("Z") || skip("z") {
                return TimeZone(secondsFromGMT: 0)
            }
            let sign: Int
            if skip("+") {
                sign = 1
            } else if skip("-") {
                sign = -1
            } else {
                return nil
            }
            guard let hours = digits(2), hours < 24 else { return nil }
            var minutes = 0
            if !isAtEnd {
                _ = skip(":")
                guard let value = digits(2), value < 60 else { return nil }
                minutes = value
            }
            return TimeZone(secondsFromGMT: sign * (hours * 3600 + minutes * 60))
        }

        /// Exactly `count` digits as a number.
        private mutating func digits(_ count: Int) -> Int? {
            guard index + count <= bytes.count else { return nil }
            var value = 0
            for offset in 0 ..< count {
                let byte = bytes[index + offset]
                guard byte >= 48, byte <= 57 else { return nil }
                value = value * 10 + Int(byte - 48)
            }
            index += count
            return value
        }

        /// The first three of one or more digits after a decimal point, as milliseconds.
        private mutating func milliseconds() -> Int? {
            var value = 0
            var count = 0
            while index < bytes.count, bytes[index] >= 48, bytes[index] <= 57 {
                if count < 3 {
                    value = value * 10 + Int(bytes[index] - 48)
                }
                index += 1
                count += 1
            }
            guard count > 0 else { return nil }
            for _ in count ..< max(count, 3) {
                value *= 10
            }
            return value
        }
    }
}
