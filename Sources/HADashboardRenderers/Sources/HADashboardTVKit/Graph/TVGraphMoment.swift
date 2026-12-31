#if os(tvOS)
import Foundation

/// Says which moment of a graph is being read, no more exactly than the graph is.
enum TVGraphMoment {
    private static let day: TimeInterval = 86400
    /// The shortest month.
    private static let month: TimeInterval = 28 * day

    /// - Parameter step: how far apart the moments that can be read are.
    static func text(_ date: Date, step: TimeInterval, presenter: DashboardEntityPresenter) -> String {
        if step >= month {
            let formatter = DateFormatter()
            formatter.locale = presenter.language
            formatter.timeZone = presenter.timeZone
            formatter.setLocalizedDateFormatFromTemplate("MMMMy")
            return formatter.string(from: date)
        }
        return step >= day ? presenter.dateText(date) : presenter.shortDateTimeText(date)
    }
}
#endif
