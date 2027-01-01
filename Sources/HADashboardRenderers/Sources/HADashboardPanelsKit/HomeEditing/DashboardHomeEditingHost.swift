import HADashboardUIKit
import SwiftUI

/// What the editors around the home dashboard need from the app beyond ``DashboardPanelsHost``:
/// the server's answers to their own requests.
///
/// The app's model of a server conforms by sending ``HomeEditingServerRequest/message`` over its
/// WebSocket; previews and tests use ``DashboardPanelsPreviewHost``, which answers from
/// ``HomeEditingPreviewServer``.
@MainActor
public protocol DashboardHomeEditingHost: DashboardPanelsHost {
    /// Reads what the editors show, or asks the server to save what they changed: the server's
    /// answer (`null` for a command that answers nothing), or what it said went wrong.
    func homeEditing(_ request: HomeEditingServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
}
