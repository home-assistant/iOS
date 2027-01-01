import AppIntents
import Foundation
import HAKit
import Shared

// MARK: - The Marketplace

extension DashboardServerClient {
    /// What the Marketplace's pages follow on the server, and nothing else.
    nonisolated static let marketplaceSubscriptions: Set<DashboardServerSubscription> = [
        .marketplaceEvents, .configEntries,
    ]

    /// A message of the pages taken apart: its type, and the fields it is sent with.
    nonisolated static func marketplaceParts(
        of message: HADashboardValue
    ) -> (name: String, fields: HADashboardValue)? {
        guard case var .object(fields) = message, let name = fields.removeValue(forKey: "type")?.stringValue else {
            return nil
        }
        return (name, .object(fields))
    }

    /// Reads what the Marketplace's pages show, or asks the server to do what they offer, through their
    /// hidden App Intent. The server's reply, or what it said went wrong with its code, which the pages act
    /// on (GitHub is not connected, the warning is not accepted).
    func marketplace(_ request: MarketplaceServerRequest) async -> Result<HADashboardValue, MarketplaceServerError> {
        guard let sent = Self.marketplaceParts(of: request.webSocketMessage),
              let command = DashboardServerCommand(rawValue: sent.name),
              let dataJSON = sent.fields.jsonText else {
            return .failure(MarketplaceServerError())
        }
        do {
            let reply = try await MarketplaceAppIntent(
                serverId: server.identifier.rawValue,
                command: command,
                dataJSON: dataJSON
            ).perform().value
            return await .success(.reading(reply: reply))
        } catch {
            Current.Log.error(Self.automationsFailureLog(command.rawValue, error: error))
            return .failure(Self.marketplaceError(error))
        }
    }

    /// What the pages are told of a failure: the server's code and words, with the key of the sentence its
    /// translations have for it, or the app's own words.
    nonisolated static func marketplaceError(_ error: Error) -> MarketplaceServerError {
        guard case let HAError.external(external) = error else {
            return MarketplaceServerError(message: error.localizedDescription)
        }
        var error = MarketplaceServerError(code: MarketplaceErrorCode(external.code), message: external.message)
        if let domain = external.translationDomain, let key = external.translationKey {
            error.translationKey = "component.\(domain).exceptions.\(key).message"
            error.translationPlaceholders = external.translationPlaceholders
        }
        return error
    }

    /// Follows what the Marketplace says for as long as the stream is read, and closes the subscription on
    /// the server when it is let go of. A server that refuses it ends the stream at once.
    func marketplaceEvents(_ subscription: MarketplaceServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            guard let sent = Self.marketplaceParts(of: subscription.webSocketMessage),
                  let name = DashboardServerSubscription(rawValue: sent.name),
                  Self.marketplaceSubscriptions.contains(name),
                  let fields = sent.fields.anyValue as? [String: Any],
                  let api = Current.api(for: server) else {
                continuation.finish()
                return
            }
            let token = DashboardServerConnection(connection: api.connection).subscribe(
                to: name,
                data: fields,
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
