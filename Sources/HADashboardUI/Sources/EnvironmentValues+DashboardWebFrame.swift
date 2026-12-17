import SwiftUI

private struct DashboardWebFrameKey: EnvironmentKey {
    static let defaultValue: ((String) -> AnyView)? = nil
}

public extension EnvironmentValues {
    /// What shows a web page inside a dashboard, for the cards that frame one: given the address
    /// the card names, as its configuration writes it, it hands back the view that loads it.
    ///
    /// A web page cannot be drawn natively, so whoever hosts the dashboard brings the web view,
    /// with what it takes to reach the server (its address, its certificates). `nil` where
    /// nobody did, and the card then says it has no native version.
    var dashboardWebFrame: ((String) -> AnyView)? {
        get { self[DashboardWebFrameKey.self] }
        set { self[DashboardWebFrameKey.self] = newValue }
    }
}
