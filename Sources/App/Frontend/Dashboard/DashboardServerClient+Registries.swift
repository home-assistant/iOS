import AppIntents
import Foundation
import Shared
import UniformTypeIdentifiers

// MARK: - Registries' editors

extension DashboardServerClient {
    /// Reads what the registries' editors and the device, entity, helper and integration pages
    /// show, or asks the server for the change they make: over the WebSocket through the
    /// registries' hidden App Intent, or over REST through its own (an entry deleted or reloaded,
    /// a picture uploaded). The server's reply, or what it said went wrong.
    func registries(_ request: RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        let serverId = server.identifier.rawValue
        guard let command = request.command.flatMap(DashboardServerCommand.init(rawValue:)) else {
            return await registriesREST(request, serverId: serverId)
        }
        do {
            // A password or a client secret is in what some of these send: none of it is logged.
            let reply = try await RegistriesAppIntent(
                serverId: serverId,
                command: command,
                dataJSON: request.data.jsonText ?? "{}"
            ).perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error(Self.registriesFailureLog(command, error: error))
            return .failure(DashboardPanelError(message: error.localizedDescription))
        }
    }

    /// What is logged of a registries' command that failed. The server can quote a field it
    /// refused in what it answers: of a command that carries a password or a secret, only its
    /// name is logged.
    nonisolated static func registriesFailureLog(_ command: DashboardServerCommand, error: Error) -> String {
        RegistriesAppIntent.secretCommands.contains(command)
            ? "Dashboard: \(command.rawValue) failed"
            : "Dashboard: \(command.rawValue) failed: \(error)"
    }

    /// The intent refuses a request that is none of the pages' endpoints.
    private func registriesREST(
        _ request: RegistriesServerRequest,
        serverId: String
    ) async -> Result<HADashboardValue, DashboardPanelError> {
        let method = request.method?.rawValue ?? ""
        let path = request.path ?? ""
        do {
            let upload = request.upload
            let reply = try await RegistriesRESTAppIntent(
                serverId: serverId,
                method: method,
                path: path,
                // The picture's bytes travel as a file, not in JSON.
                file: upload.map {
                    IntentFile(data: $0.data, filename: $0.fileName, type: UTType(mimeType: $0.contentType))
                },
                contentType: upload?.contentType
            ).perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error("Dashboard: \(method) \(path) failed: \(Self.loggedReason(error))")
            return .failure(DashboardPanelError(message: Self.flowErrorMessage(error)))
        }
    }
}
