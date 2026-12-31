import Foundation

/// What the system's picker needs to change a date, a time or both, and the call that stores it.
public struct WatchEntityDateEdit: Equatable {
    public var date: Date
    public var hasDate: Bool
    public var hasTime: Bool
    public var domain: String

    public init(date: Date, hasDate: Bool, hasTime: Bool, domain: String) {
        self.date = date
        self.hasDate = hasDate
        self.hasTime = hasTime
        self.domain = domain
    }

    /// The call that stores a picked value, in the form each of the date and time domains takes.
    public func command(for picked: Date, calendar: Calendar = .current) -> WatchEntityCommand {
        let formatter = DateFormatter()
        formatter.calendar = calendar
        formatter.timeZone = calendar.timeZone
        formatter.locale = Locale(identifier: "en_US_POSIX")
        func text(_ format: String) -> String {
            formatter.dateFormat = format
            return formatter.string(from: picked)
        }
        let day = text("yyyy-MM-dd")
        let time = text("HH:mm:ss")
        switch Domain(rawValue: domain) {
        case .inputDatetime:
            var data: [String: AnyHashable] = [:]
            if hasDate, hasTime {
                data["datetime"] = "\(day) \(time)"
            } else if hasDate {
                data["date"] = day
            } else {
                data["time"] = time
            }
            return WatchEntityCommand(domain: domain, service: "set_datetime", data: data)
        case .date:
            return WatchEntityCommand(domain: domain, service: "set_value", data: ["date": day])
        case .time:
            return WatchEntityCommand(domain: domain, service: "set_value", data: ["time": time])
        default:
            return WatchEntityCommand(
                domain: domain,
                service: "set_value",
                data: ["datetime": ISO8601DateFormatter().string(from: picked)]
            )
        }
    }
}
