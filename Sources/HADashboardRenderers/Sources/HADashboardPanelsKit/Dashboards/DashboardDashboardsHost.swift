import HADashboardUIKit
import SwiftUI

/// What the pages of the dashboards slice need from the app beyond ``DashboardPanelsHost``: the
/// server's answers to their own requests.
///
/// The app's model of a server conforms by sending ``DashboardsServerRequest/message`` over its
/// WebSocket; previews and tests use ``DashboardPanelsPreviewHost``, which answers from
/// ``DashboardsPreviewServer``.
@MainActor
public protocol DashboardDashboardsHost: DashboardPanelsHost {
    /// Reads what the pages show, or asks the server to do what they offer: the server's answer
    /// (`null` for a command that answers nothing), or what it said went wrong. The error's
    /// message is the server's own, which the pages show; for a dashboard that has no stored
    /// configuration it is the server's `config_not_found` code or its "No config found." message.
    func dashboards(_ request: DashboardsServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
}
