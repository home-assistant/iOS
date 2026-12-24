import AppIntents
import Foundation
import HAKit
import Shared

// MARK: - Apps (the Supervisor's)

extension DashboardServerClient {
    /// What the Apps pages follow on the server: the Supervisor's events, and nothing else.
    nonisolated static let appsSubscriptions: Set<DashboardServerSubscription> = [.supervisorEvents]

    /// The fields a request of the Apps pages is sent with through `supervisor/api`, beside the
    /// command's type: `endpoint`, `method`, and `data` and `timeout` when the frontend sends
    /// them. `nil` for a request over REST.
    nonisolated static func appsFields(of message: AppsServerMessage) -> HADashboardValue? {
        guard case var .object(fields)? = message.webSocketMessage,
              fields.removeValue(forKey: "type") == .string(AppsAppIntent.command.rawValue) else {
            return nil
        }
        return .object(fields)
    }

    /// What is logged of a request of the Apps pages: the Supervisor's endpoint with its method, or
    /// the REST path, and never what it is sent with (an app's options can hold passwords).
    nonisolated static func appsLogName(of message: AppsServerMessage) -> String {
        switch message {
        case let .supervisor(endpoint, method, _, _):
            "\(AppsAppIntent.command.rawValue) \(method.rawValue) \(endpoint)"
        case let .rest(path):
            "GET \(path)"
        }
    }

    /// Reads what the Apps pages show, or asks the Supervisor to do what they offer: through
    /// `supervisor/api` by the pages' hidden App Intent, or over REST by its own (an app's
    /// changelog, as text). The Supervisor's reply, or what it said went wrong.
    ///
    /// A request that is none of the pages' own (another endpoint, a slug that is not one) is not
    /// sent at all. Nothing of what is sent is logged, nor what the Supervisor says of it beyond
    /// the kind of failure.
    func apps(_ request: AppsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        let message = request.message
        let name = Self.appsLogName(of: message)
        let serverId = server.identifier.rawValue
        if case let .rest(path) = message {
            guard AppsRESTEndpoint.endpoint(path: path) != nil else {
                Current.Log.error("Dashboard: \(name) is not a path the Apps pages read")
                return .failure(DashboardPanelError(message: nil))
            }
            do {
                let text = try await AppsRESTAppIntent(serverId: serverId, path: path).perform().value
                return .success(.string(text ?? ""))
            } catch {
                Current.Log.error(Self.automationsFailureLog(name, error: error))
                return .failure(DashboardPanelError(message: Self.flowErrorMessage(error)))
            }
        }
        guard let fields = Self.appsFields(of: message), let dataJSON = fields.jsonText,
              let sent = fields.anyValue as? [String: Any], AppsSupervisorEndpoint.allows(fields: sent) else {
            Current.Log.error("Dashboard: \(name) is not a call the Apps pages make")
            return .failure(DashboardPanelError(message: nil))
        }
        do {
            let reply = try await AppsAppIntent(serverId: serverId, dataJSON: dataJSON).perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error(Self.automationsFailureLog(name, error: error))
            return .failure(Self.dashboardsError(error))
        }
    }

    /// Follows the Supervisor's events for as long as the stream is read, and closes the
    /// subscription on the server when it is let go of. A server that refuses the subscription
    /// (one without the Supervisor, a user who is no administrator) ends the stream at once.
    func appsEvents(_ subscription: AppsServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            guard let name = DashboardServerSubscription(rawValue: subscription.rawValue),
                  Self.appsSubscriptions.contains(name),
                  let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: name,
                data: [:],
                failed: { error in
                    Current.Log.info(Self.automationsFailureLog(name.rawValue, error: error))
                    continuation.finish()
                },
                handler: { message in
                    continuation.yield(message)
                }
            )
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }
}
