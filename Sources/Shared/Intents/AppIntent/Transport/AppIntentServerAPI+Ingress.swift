import Foundation
import HAKit

/// What it takes to show an add-on's interface in a web view: where the server passes it through
/// (ingress), and a session that lets it be loaded.
public extension AppIntentServerAPI {
    /// The address of an add-on's interface on the server and a session for it, as JSON with
    /// `url` and `session`.
    ///
    /// The session is the value of the `ingress_session` cookie the server asks for under
    /// `/api/hassio_ingress/`. It runs out unless it is asked about every so often: hand back the
    /// one from last time and it is kept alive, or replaced if it has run out.
    ///
    /// - Parameter session: the session from last time, if there is one.
    static func addonIngress(slug: String, session: String?, on server: Server) async throws -> String {
        #if os(watchOS)
        throw ShortcutAppIntentError(L10n.AppIntents.Error.noServer)
        #else
        let url = try await ingressURL(slug: slug, on: server)
        var current = session.flatMap { $0.isEmpty ? nil : $0 }
        if let kept = current, await !isIngressSessionValid(kept, on: server) {
            current = nil
        }
        let valid: String = if let current { current } else { try await newIngressSession(slug: slug, on: server) }
        return try jsonText(from: .dictionary(["url": url, "session": valid]))
        #endif
    }

    #if !os(watchOS)
    /// A server from before the dedicated commands answers them with an error, and the same
    /// question is then put to the Supervisor's API, which it passes through for administrators.
    private static func ingressURL(slug: String, on server: Server) async throws -> String {
        let info: HAData
        do {
            info = try await send(.ingressInfo, on: server, data: ["slug": slug])
        } catch {
            info = try await send(
                .supervisorAPI,
                on: server,
                data: ["endpoint": "/addons/\(slug)/info", "method": "get"]
            )
        }
        guard let url: String = try? info.decode("ingress_url"), !url.isEmpty else {
            throw ShortcutAppIntentError(L10n.AppIntents.Error.invalidResponse)
        }
        return url
    }

    private static func newIngressSession(slug: String, on server: Server) async throws -> String {
        let reply: HAData
        do {
            reply = try await send(.ingressSession, on: server, data: ["slug": slug])
        } catch {
            reply = try await send(.supervisorAPI, on: server, data: ["endpoint": "/ingress/session", "method": "post"])
        }
        return try reply.decode("session")
    }

    private static func isIngressSessionValid(_ session: String, on server: Server) async -> Bool {
        do {
            _ = try await send(.ingressValidateSession, on: server, data: ["session": session])
            return true
        } catch {
            let legacy = try? await send(.supervisorAPI, on: server, data: [
                "endpoint": "/ingress/validate_session",
                "method": "post",
                "data": ["session": session],
            ])
            return legacy != nil
        }
    }
    #endif
}
