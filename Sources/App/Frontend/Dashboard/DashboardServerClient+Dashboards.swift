import AppIntents
import Foundation
import HAKit
import Shared

// MARK: - The dashboards' settings, their resources, the energy configuration, the profile's sheets

extension DashboardServerClient {
    /// Reads what the dashboards' pages show, or asks the server for the change they make, through
    /// their hidden App Intent. The fields go as the pages wrote them, a `null` among them
    /// included. The server's reply, or what it said went wrong, in its own words.
    func dashboards(_ request: DashboardsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        guard let command = DashboardServerCommand(rawValue: request.command) else {
            Current.Log.error("Dashboard: \(request.command) is not a command the app sends")
            return .failure(DashboardPanelError(message: nil))
        }
        return await dashboardsReply(to: command, dataJSON: request.data.jsonText ?? "{}")
            .map { HADashboardValue(jsonText: $0) ?? .null }
    }

    /// A dashboard's configuration as the server stores it, for its editor: a save replaces the
    /// whole of it, so nothing of it may be lost on the way here, a `null` least of all.
    func rawDashboardConfiguration(urlPath: String?) async -> Result<Any, DashboardPanelError> {
        let request = DashboardsServerRequest.dashboardConfig(urlPath: urlPath, force: true)
        return await dashboardsReply(to: .dashboardConfiguration, dataJSON: request.data.jsonText ?? "{}")
            .flatMap { reply in
                let configuration = try? JSONSerialization.jsonObject(
                    with: Data(reply.utf8),
                    options: .fragmentsAllowed
                )
                return configuration.map { .success($0) } ?? .failure(DashboardPanelError(message: nil))
            }
    }

    /// The server's reply to a command, as the JSON it came in.
    private func dashboardsReply(
        to command: DashboardServerCommand,
        dataJSON: String
    ) async -> Result<String, DashboardPanelError> {
        do {
            // A whole dashboard, or what is typed to set up an authentication module, is in what
            // some of these send: none of it is logged.
            let reply = try await DashboardsAppIntent(
                serverId: server.identifier.rawValue,
                command: command,
                dataJSON: dataJSON
            ).perform().value
            return .success(reply ?? "null")
        } catch {
            Current.Log.error(Self.dashboardsFailureLog(command, error: error))
            return .failure(Self.dashboardsError(error))
        }
    }

    /// What is logged of a dashboards' command that failed. The server can quote a field it
    /// refused in what it answers: of a command that carries a whole dashboard or an
    /// authentication code, only its name is logged.
    nonisolated static func dashboardsFailureLog(_ command: DashboardServerCommand, error: Error) -> String {
        DashboardsAppIntent.unloggedCommands.contains(command)
            ? "Dashboard: \(command.rawValue) failed"
            : "Dashboard: \(command.rawValue) failed: \(error)"
    }

    /// What the pages are told of a failure: the server's own words, which they show, with its
    /// code before them when they do not already say it. A dashboard with nothing stored answers
    /// `config_not_found`, which is how the pages know it is still generated.
    nonisolated static func dashboardsError(_ error: Error) -> DashboardPanelError {
        guard case let HAError.external(external) = error else {
            return DashboardPanelError(message: error.localizedDescription)
        }
        if external.message.isEmpty {
            return DashboardPanelError(message: external.code)
        }
        // The pages read a missing configuration from the words or from the code: the code is
        // handed over when the words are not the ones they know.
        if external.code == missingConfigurationCode, !DashboardTakeControl.isMissingConfig(external.message) {
            return DashboardPanelError(message: external.code)
        }
        return DashboardPanelError(message: external.message)
    }

    /// The server's code for a dashboard that has no stored configuration.
    nonisolated static let missingConfigurationCode = "config_not_found"
}
