import AppIntents
import Foundation
import HAKit
import Shared

// MARK: - The editors around the home dashboard

extension DashboardServerClient {
    /// Reads what the editors around the home dashboard show, or asks the server to save what
    /// they changed, through their hidden App Intent. The server's reply, or what it said went
    /// wrong, in its own words.
    func homeEditing(_ request: HomeEditingServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        let intent = HomeEditingAppIntent()
        intent.serverId = server.identifier.rawValue
        intent.command = request.command
        intent.dataJSON = request.data.jsonText ?? "{}"
        do {
            let reply = try await intent.perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error("Dashboard: \(request.command) failed: \(error)")
            return .failure(Self.dashboardsError(error))
        }
    }
}
