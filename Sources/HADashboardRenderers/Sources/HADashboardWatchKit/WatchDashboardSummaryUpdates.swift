#if os(watchOS)
import HADashboardKit
import SwiftUI

/// Has the host keep what the summaries on screen count fresh.
///
/// A summary counts across many entities, too many to ask for one by one as
/// ``WatchDashboardEntityUpdates`` does. So a summary says when it is on screen, for the host to ask for
/// the states it reads in one go, and to stop asking once none is.
///
/// Two views can draw the same summary: it is on screen until each that started it has stopped it. A
/// summary with nothing to say is not drawn, so it is not on screen either: it comes back when all of the
/// states are read.
public struct WatchDashboardSummaryUpdates {
    /// A summary came on screen.
    public var start: (HADashboardHomeSummaryCard) -> Void
    /// It went off it.
    public var stop: (HADashboardHomeSummaryCard) -> Void

    public init(
        start: @escaping (HADashboardHomeSummaryCard) -> Void = { _ in },
        stop: @escaping (HADashboardHomeSummaryCard) -> Void = { _ in }
    ) {
        self.start = start
        self.stop = stop
    }
}

public extension EnvironmentValues {
    @Entry var watchDashboardSummaryUpdates = WatchDashboardSummaryUpdates()
}
#endif
