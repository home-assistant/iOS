#if os(tvOS)
import Foundation

/// A stretch of time a graph can be opened on, up to now.
struct TVGraphRange: Hashable, Identifiable {
    let hours: Double

    var id: Double {
        hours
    }

    static let history = [6, 24, 72, 168].map(TVGraphRange.init)
    static let statistics = [24, 168, 720, 2160, 8760].map(TVGraphRange.init)

    /// The ranges offered, the card's own among them.
    static func offered(_ ranges: [TVGraphRange], own: TVGraphRange) -> [TVGraphRange] {
        (Set(ranges).union([own])).sorted { $0.hours < $1.hours }
    }

    /// "24 hours", "7 days", "1 year", in the user's language.
    func title(locale: Locale) -> String {
        var calendar = Calendar(identifier: .gregorian)
        calendar.locale = locale
        let formatter = DateComponentsFormatter()
        formatter.calendar = calendar
        formatter.unitsStyle = .full
        formatter.maximumUnitCount = 1
        let (unit, components): (NSCalendar.Unit, DateComponents) = if hours
            .truncatingRemainder(dividingBy: 8760) == 0 {
            (.year, DateComponents(year: Int(hours / 8760)))
        } else if hours >= 48, hours.truncatingRemainder(dividingBy: 24) == 0 {
            (.day, DateComponents(day: Int(hours / 24)))
        } else {
            (.hour, DateComponents(hour: Int(hours.rounded(.up))))
        }
        formatter.allowedUnits = unit
        return formatter.string(from: components) ?? ""
    }

    /// How long each period of a statistics graph is over the range, for one that is not the card's own:
    /// enough of them to see a shape, few enough to tell apart.
    func statisticsPeriod(isLine: Bool) -> HADashboardStatisticsGraphPeriod {
        switch hours {
        case ...48: .hour
        case ...168: isLine ? .hour : .day
        case ...2160: .day
        default: isLine ? .day : .month
        }
    }
}
#endif
