import SwiftUI

private struct DashboardCameraStreamKey: EnvironmentKey {
    static let defaultValue: ((String) -> AnyView)? = nil
}

public extension EnvironmentValues {
    /// What plays a camera's live stream, for a camera's details: given the camera's entity id, it
    /// hands back the view that plays it, as the frontend's `ha-camera-player` does.
    ///
    /// A stream needs what only whoever hosts the dashboard has (a player, the server's address
    /// and certificates), so that host brings it. `nil` where nobody did, and the details show the
    /// camera's still, fetched again every few seconds.
    var dashboardCameraStream: ((String) -> AnyView)? {
        get { self[DashboardCameraStreamKey.self] }
        set { self[DashboardCameraStreamKey.self] = newValue }
    }
}
