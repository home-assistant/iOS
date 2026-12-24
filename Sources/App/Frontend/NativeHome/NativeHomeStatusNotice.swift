import Foundation
import HADashboardRuntimeKit

/// What the app's own pages have to say about their server over the tab bar, if anything.
enum NativeHomeStatusNotice: Equatable {
    /// Home Assistant is still starting: the home is drawn from what it has loaded so far.
    case starting
    /// Home Assistant has just started; `issues` integrations failed to set up.
    case started(issues: Int)
    /// The server is out of reach.
    case disconnected

    /// What there is to say. A server out of reach is said there only where the experiment's
    /// configuration puts it there; its startup always is, and has nothing said of it while the
    /// server cannot be reached.
    static func current(
        startup: StartupNotice?,
        connectionStatus: NativeHomeConnectionStatus,
        disconnectedStyle: NativeHomeDisconnectedStyle
    ) -> NativeHomeStatusNotice? {
        if connectionStatus == .disconnected {
            return disconnectedStyle == .bottomAccessory ? .disconnected : nil
        }
        switch startup {
        case .starting: return .starting
        case let .started(issues): return .started(issues: issues)
        case nil: return nil
        }
    }
}
