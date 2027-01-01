import HADashboardUIKit
import SwiftUI

/// What the system's pages, the developer tools and the discovery browsers of this folder need
/// from the app beyond what every page needs: the server's answers to their requests, and what
/// they follow on the server while they are shown.
@MainActor
public protocol DashboardSystemPagesHost: DashboardPanelsHost {
    /// Sends a request as ``SystemPagesServerRequest/call`` says it is sent, and hands back the
    /// server's answer (`null` for a request that answers nothing, a string for a REST call that
    /// answers text), or what it said went wrong.
    ///
    /// The pages have asked the user first where the frontend asks
    /// (``SystemPagesServerRequest/isDestructive``), and offer what only administrators may do to
    /// administrators only; a host may still refuse either.
    func systemPages(_ request: SystemPagesServerRequest) async -> Result<HADashboardValue, SystemPagesServerError>

    /// What the server sends for a subscription from now on, started as
    /// ``SystemPagesSubscription/call`` says. The stream ends when the server stops sending, and
    /// the subscription when whoever reads the stream stops.
    func systemPagesEvents(_ subscription: SystemPagesSubscription) -> AsyncStream<HADashboardValue>
}
