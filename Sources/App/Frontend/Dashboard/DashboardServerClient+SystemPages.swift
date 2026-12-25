import AppIntents
import Foundation
import HAKit
import Shared

// MARK: - The system's pages, the developer tools and the discovery browsers

extension DashboardServerClient {
    /// Reads what the system's pages show, or asks the server for what they do, as the request
    /// says it is sent: over the WebSocket through the pages' hidden App Intent, or over REST
    /// through its own (a log's text, an entity's state, a backup's file). The server's reply, or what it refused
    /// with: its error's code, which the pages act on, and its words.
    func systemPages(_ request: SystemPagesServerRequest) async -> Result<HADashboardValue, SystemPagesServerError> {
        await systemPages(request.call)
    }

    /// Sends a call of the pages, or refuses one whose command is none of the app's.
    func systemPages(_ call: SystemPagesServerCall) async -> Result<HADashboardValue, SystemPagesServerError> {
        let serverId = server.identifier.rawValue
        switch call.transport {
        case let .webSocket(type):
            guard let command = DashboardServerCommand(rawValue: type) else {
                Current.Log.error("Dashboard: \(type) is not a command the app sends")
                return .failure(SystemPagesServerError())
            }
            do {
                // The fields go as the pages wrote them, a `null` among them included. The key
                // backups are encrypted with is in what some of these send: none of it is logged.
                let reply = try await SystemPagesAppIntent(
                    serverId: serverId,
                    command: command,
                    dataJSON: call.fields.jsonText ?? "{}"
                ).perform().value
                return .success(HADashboardValue(jsonText: reply) ?? .null)
            } catch {
                Current.Log.error(Self.systemPagesFailureLog(command, error: error))
                return .failure(Self.systemPagesError(error))
            }
        case let .rest(method, path):
            do {
                let reply = try await SystemPagesRESTAppIntent(
                    serverId: serverId,
                    method: method.rawValue,
                    path: path,
                    bodyJSON: call.fields.jsonText ?? "{}",
                    file: call.upload.map { IntentFile(fileURL: $0.file, filename: $0.fileName) },
                    contentType: call.upload?.contentType
                ).perform().value
                return .success(call.answersText ? .string(reply ?? "") : HADashboardValue(jsonText: reply) ?? .null)
            } catch {
                Current.Log.error("Dashboard: \(call.key) failed: \(Self.loggedReason(error))")
                return .failure(Self.systemPagesError(error))
            }
        }
    }

    /// What is logged of a system page's command that failed. The server can quote a field it
    /// refused in what it answers: of a command that carries the backups' key, only its name is
    /// logged.
    nonisolated static func systemPagesFailureLog(_ command: DashboardServerCommand, error: Error) -> String {
        SystemPagesAppIntent.secretCommands.contains(command)
            ? "Dashboard: \(command.rawValue) failed"
            : "Dashboard: \(command.rawValue) failed: \(error)"
    }

    /// What the pages are told of a failure: the code and the words of the server's WebSocket
    /// error (`password_incorrect`, `unknown_command`), a REST failure's status as its code with
    /// the `message` of what it answered, else the error's own description.
    nonisolated static func systemPagesError(_ error: Error) -> SystemPagesServerError {
        if case let HAError.external(external) = error {
            return SystemPagesServerError(code: external.code, message: external.message)
        }
        if case let HomeAssistantRESTError.unacceptableStatus(code, _) = error {
            return SystemPagesServerError(code: String(code), message: flowErrorMessage(error))
        }
        return SystemPagesServerError(message: error.localizedDescription)
    }

    /// The subscriptions the system's pages follow, and no other.
    nonisolated static let systemPagesSubscriptions: Set<DashboardServerSubscription> = [
        .backupEvents, .integrationLog, .systemHealth, .systemStatus, .dhcpDiscovery, .ssdpDiscovery,
        .zeroconfDiscovery,
    ]

    /// What a subscription of the system's pages is started as: which of the app's subscriptions,
    /// and the fields beside its type. `nil` for anything the pages do not follow.
    nonisolated static func systemPagesSubscription(
        _ call: SystemPagesServerCall
    ) -> (subscription: DashboardServerSubscription, data: [String: Any])? {
        guard case let .webSocket(type) = call.transport,
              let kind = DashboardServerSubscription(rawValue: type), systemPagesSubscriptions.contains(kind) else {
            return nil
        }
        return (kind, call.fields.anyValue as? [String: Any] ?? [:])
    }

    /// Follows what a system page follows on the server for as long as the stream is read: the
    /// backup manager's steps, an integration's log, the system's health and load, what was
    /// discovered on the network. The stream ends when the server refuses the subscription.
    func systemPagesEvents(_ subscription: SystemPagesSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            guard let start = Self.systemPagesSubscription(subscription.call), let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: start.subscription,
                data: start.data,
                failed: { error in
                    Current.Log.error("Dashboard: following \(start.subscription.rawValue) failed: \(error)")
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
