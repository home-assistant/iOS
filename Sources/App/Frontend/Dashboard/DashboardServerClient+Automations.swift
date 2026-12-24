import AppIntents
import Foundation
import HAKit
import Shared

// MARK: - Automation, script and scene editors, traces and blueprints

extension DashboardServerClient {
    /// Reads what the automation, script and scene editors, the traces and the blueprints show, or
    /// asks the server to do what they offer: over the WebSocket through the editors' hidden App
    /// Intent, or over REST through its own (a stored configuration read, written or deleted). The
    /// server's reply, or what it said went wrong.
    ///
    /// Each request's fields are sent as the pages give them. Neither they nor what the server says
    /// of them is logged: a trigger can hold a webhook's id, which is a secret, and the server
    /// quotes what it refuses.
    func automations(_ request: AutomationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        let serverId = server.identifier.rawValue
        guard let name = request.command else {
            return await automationsREST(request, serverId: serverId)
        }
        guard let command = DashboardServerCommand(rawValue: name) else {
            Current.Log.error("Dashboard: \(name) is not a command the app sends")
            return .failure(DashboardPanelError(message: nil))
        }
        // Fields that cannot be written as JSON (a number that is none) are not sent as none at all.
        guard let dataJSON = (request.body ?? .object([:])).jsonText else {
            Current.Log.error("Dashboard: the fields of \(name) are not JSON")
            return .failure(DashboardPanelError(message: nil))
        }
        do {
            let reply = try await AutomationsAppIntent(
                serverId: serverId,
                command: command,
                dataJSON: dataJSON
            ).perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error(Self.automationsFailureLog(command.rawValue, error: error))
            return .failure(DashboardPanelError(message: error.localizedDescription))
        }
    }

    /// What is logged of an editor's request that failed: its name and the kind of failure. What
    /// the server said goes to the editor alone: it can quote what was written.
    nonisolated static func automationsFailureLog(_ name: String, error: Error) -> String {
        switch error {
        case let HomeAssistantRESTError.unacceptableStatus(code, _):
            "Dashboard: \(name) failed with status \(code)"
        case let HAError.external(external):
            "Dashboard: \(name) failed: \(external.code)"
        default:
            "Dashboard: \(name) failed"
        }
    }

    private func automationsREST(
        _ request: AutomationsServerRequest,
        serverId: String
    ) async -> Result<HADashboardValue, DashboardPanelError> {
        // What is not one of the editors' addresses the intent refuses.
        let method = request.method?.rawValue ?? ""
        let path = request.path ?? ""
        do {
            let reply = try await AutomationsRESTAppIntent(
                serverId: serverId,
                method: method,
                path: path,
                // A configuration is written as the editor holds it.
                bodyJSON: request.body?.jsonText
            ).perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error(Self.automationsFailureLog("\(method) \(path)", error: error))
            // What the server said of what it refused is what the editor shows.
            return .failure(DashboardPanelError(message: Self.flowErrorMessage(error)))
        }
    }

    /// Follows what the editors follow on the server (the triggers and conditions the integrations
    /// offer, a trigger firing, a condition holding) for as long as the stream is read. A server
    /// that refuses the subscription ends the stream: the editors then do without.
    func automationsUpdates(_ subscription: AutomationsServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            guard let api = Current.api(for: server),
                  let name = DashboardServerSubscription(rawValue: subscription.command),
                  let fields = subscription.body.anyValue as? [String: Any] else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: name,
                data: fields,
                failed: { error in
                    Current.Log.info(Self.automationsFailureLog(name.rawValue, error: error))
                    continuation.finish()
                }
            ) { message in
                continuation.yield(message)
            }
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }
}
