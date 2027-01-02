import HADashboardUIKit
import SwiftUI

extension EnergyDateRange {
    /// The period selector's title (`_simpleRange`): "Thu, Dec 18", "December", "Oct–Dec", "2026",
    /// "Dec 11–Dec 18".
    func title(presenter: DashboardEntityPresenter, calendar: Calendar) -> String {
        func format(_ date: Date, _ template: String) -> String {
            let formatter = DateFormatter()
            formatter.locale = presenter.language
            formatter.timeZone = presenter.timeZone
            formatter.setLocalizedDateFormatFromTemplate(template)
            return formatter.string(from: date)
        }
        switch kind(calendar: calendar) {
        case .day: return format(start, "EEEMMMd")
        case .month: return format(start, "MMMM")
        case .year: return format(start, "y")
        case .quarter, .twelveMonths, .months: return "\(format(start, "MMM"))–\(format(end, "MMM"))"
        case .other: return "\(format(start, "MMMd"))–\(format(end, "MMMd"))"
        }
    }

    /// The years under the title, when they are not this one's: "2025", "2025–2026".
    func subtitle(calendar: Calendar) -> String? {
        subtitleYears(calendar: calendar).map { years in years.end.map { "\(years.start)–\($0)" } ?? "\(years.start)" }
    }
}
