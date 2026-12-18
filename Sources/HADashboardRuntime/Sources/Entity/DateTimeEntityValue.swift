import Foundation
import HAVocabulary

/// The day and the time of day an entity holds, read from its state: a `date`, a `time`, a
/// `datetime` or an `input_datetime`, which each write theirs differently, and take a change
/// through a different service.
public struct DateTimeEntityValue: Equatable {
    /// A day on the calendar: year, month and day.
    public struct Day: Equatable {
        public var year: Int
        public var month: Int
        public var day: Int

        /// `2020-01-31`.
        public var text: String {
            String(format: "%04d-%02d-%02d", year, month, day)
        }

        public init(year: Int, month: Int, day: Int) {
            self.year = year
            self.month = month
            self.day = day
        }

        public init?(_ text: String) {
            let parts = text.split(separator: "-").map { Int($0) }
            guard parts.count == 3, let year = parts[0], let month = parts[1], let day = parts[2] else {
                return nil
            }
            self.init(year: year, month: month, day: day)
        }
    }

    public let domain: Domain
    /// Whether the entity holds a day, and a time of day.
    public let hasDay: Bool
    public let hasTime: Bool
    /// What it holds now. `nil` while its state is unknown.
    public var day: Day?
    public var time: TimeOfDay?

    /// - Parameter calendar: the calendar a `datetime`, which is an instant, is split into a day
    ///   and a time of day with. The frontend splits it on the device's clock.
    public init?(domain: Domain, state: String, attributes: [String: Any], calendar: Calendar) {
        self.domain = domain
        switch domain {
        case .date:
            self.hasDay = true
            self.hasTime = false
            self.day = Day(state)
        case .time:
            self.hasDay = false
            self.hasTime = true
            self.time = TimeOfDay(state)
        case .dateTime:
            self.hasDay = true
            self.hasTime = true
            if let instant = Self.instant(state) {
                let parts = calendar.dateComponents([.year, .month, .day, .hour, .minute, .second], from: instant)
                self.day = Day(year: parts.year ?? 1970, month: parts.month ?? 1, day: parts.day ?? 1)
                self.time = TimeOfDay(hour: parts.hour ?? 0, minute: parts.minute ?? 0, second: parts.second ?? 0)
            }
        case .inputDatetime:
            self.hasDay = attributes["has_date"] as? Bool ?? false
            self.hasTime = attributes["has_time"] as? Bool ?? false
            let parts = state.split(separator: " ").map(String.init)
            self.day = hasDay ? parts.first.flatMap(Day.init) : nil
            self.time = hasTime ? parts.last.flatMap(TimeOfDay.init) : nil
        default:
            return nil
        }
    }

    /// The service that sets the entity to what this holds, and what it is sent.
    public func request(calendar: Calendar) -> (service: Service, data: [String: String])? {
        switch domain {
        case .date:
            return day.map { (.setValue, ["date": $0.text]) }
        case .time:
            return time.map { (.setValue, ["time": $0.text]) }
        case .dateTime:
            guard let day, let time else { return nil }
            let parts = DateComponents(
                year: day.year, month: day.month, day: day.day,
                hour: time.hour, minute: time.minute, second: time.second
            )
            return calendar.date(from: parts).map { (.setValue, ["datetime": Self.iso.string(from: $0)]) }
        case .inputDatetime:
            var data: [String: String] = [:]
            data["date"] = hasDay ? day?.text : nil
            data["time"] = hasTime ? time?.text : nil
            return data.isEmpty ? nil : (.setDatetime, data)
        default:
            return nil
        }
    }

    private static let iso: ISO8601DateFormatter = {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter
    }()

    private static func instant(_ text: String) -> Date? {
        let plain = ISO8601DateFormatter()
        return plain.date(from: text) ?? iso.date(from: text)
    }
}
