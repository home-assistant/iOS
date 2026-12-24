import AppIntents
import Foundation
import HAKit
import Shared

// MARK: - Voice assistants

extension DashboardServerClient {
    /// What the voice assistants' and Home Assistant Cloud's pages follow on the server: a pipeline's
    /// run, and signing in to Cloud and out of it.
    nonisolated static let voiceSubscriptions: Set<DashboardServerSubscription> = [.assistPipelineRun, .cloudEvents]

    /// Reads what the voice assistants' and Home Assistant Cloud's pages show, or asks the server to
    /// do what they offer: over the WebSocket through the pages' hidden App Intent, or over REST
    /// through its own (a sentence for an engine to speak, signing out of Cloud). The server's reply,
    /// or what it said went wrong.
    ///
    /// Each request's fields are sent as the pages give them, a `null` among them as `null`. A
    /// request that is none of the pages' own (a satellite's settings) is not sent at all, nor is
    /// one with a password: that is ``cloudAccount(_:)``'s.
    func voice(_ request: VoiceServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        let serverId = server.identifier.rawValue
        guard let name = request.command else {
            return await voiceREST(request, serverId: serverId)
        }
        guard let command = DashboardServerCommand(rawValue: name), VoiceAppIntent.commands.contains(command),
              let dataJSON = request.data.jsonText else {
            Current.Log.error("Dashboard: \(name) is not a request the voice assistants' pages send")
            return .failure(DashboardPanelError(message: nil))
        }
        do {
            let reply = try await VoiceAppIntent(serverId: serverId, command: command, dataJSON: dataJSON)
                .perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error(Self.automationsFailureLog(command.rawValue, error: error))
            return .failure(DashboardPanelError(message: error.localizedDescription))
        }
    }

    private func voiceREST(
        _ request: VoiceServerRequest,
        serverId: String
    ) async -> Result<HADashboardValue, DashboardPanelError> {
        guard let method = request.method, let path = request.path,
              VoiceEndpoint.endpoint(method: method.rawValue, path: path) != nil,
              let bodyJSON = request.data.jsonText else {
            Current.Log.error("Dashboard: the voice assistants' pages send nothing to \(request.path ?? "")")
            return .failure(DashboardPanelError(message: nil))
        }
        do {
            let reply = try await VoiceRESTAppIntent(
                serverId: serverId,
                method: method.rawValue,
                path: path,
                bodyJSON: bodyJSON
            ).perform().value
            return .success(HADashboardValue(jsonText: reply) ?? .null)
        } catch {
            Current.Log.error(Self.automationsFailureLog("\(method.rawValue) \(path)", error: error))
            // What the server said of what it refused is what the page shows.
            return .failure(DashboardPanelError(message: Self.flowErrorMessage(error)))
        }
    }

    /// Signs in to Home Assistant Cloud, makes an account or has a new password sent. The server's
    /// reply, or what it refused with: its code (a second factor is asked for, the account is
    /// connected elsewhere), which the forms act on, and its words.
    ///
    /// Posted straight to the server, not through an App Intent, whose parameters are the system's to
    /// keep; and a log says which endpoint and what code, never what was sent or answered.
    func cloudAccount(_ request: VoiceServerRequest) async -> Result<HADashboardValue, VoiceServerError> {
        guard let endpoint = CloudAccountEndpoint.endpoint(method: request.method?.rawValue, path: request.path),
              let body = request.data.anyValue as? [String: Any], endpoint.allows(body: body) else {
            let address = request.path ?? request.command ?? ""
            Current.Log.error("Dashboard: Cloud's account forms send nothing to \(address)")
            return .failure(VoiceServerError())
        }
        do {
            let data = try await HomeAssistantRESTClient.send(
                server: server,
                method: .post,
                path: endpoint.pathComponents,
                body: body,
                // A wrong password is answered with a 401, which says nothing of the app's token.
                keepsTokenWhenRefusedWithCode: true
            )
            return .success(HADashboardValue(jsonText: String(decoding: data, as: UTF8.self)) ?? .null)
        } catch {
            let refusal = Self.cloudAccountError(error)
            let failure = Self.automationsFailureLog("POST \(endpoint.rawValue)", error: error)
            Current.Log.error("\(failure) (\(refusal.code ?? "no code"))")
            return .failure(refusal)
        }
    }

    /// Why an account form was refused: the `code` and the `message` of what the server answered.
    nonisolated static func cloudAccountError(_ error: Error) -> VoiceServerError {
        var code: String?
        if case let HomeAssistantRESTError.unacceptableStatus(_, body?) = error {
            code = HomeAssistantRESTClient.refusalCode(in: Data(body.utf8))
        }
        return VoiceServerError(code: code, message: flowErrorMessage(error))
    }

    /// What the server sends for a subscription of the pages, until the stream is let go of. A server
    /// that refuses it, or a subscription that is none of the pages', ends the stream at once.
    ///
    /// A pipeline's run from text says of itself how it goes, and ends the stream when it does. It is
    /// asked for once: when the connection drops the stream ends, and the run is not asked for again,
    /// since the sentence would be acted on twice. Signing in to Cloud and out of it is followed for as
    /// long as the pages ask, across reconnections.
    func voiceEvents(_ subscription: VoiceServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            guard let name = DashboardServerSubscription(rawValue: subscription.command),
                  Self.voiceSubscriptions.contains(name),
                  let api = Current.api(for: server),
                  let fields = subscription.data.anyValue as? [String: Any] else {
                continuation.finish()
                return
            }
            let connection = DashboardServerConnection(connection: api.connection)
            let failed: @MainActor (HAError) -> Void = { error in
                Current.Log.info("Dashboard: the server refused \(name.rawValue): \(error)")
                continuation.finish()
            }
            let handler: @MainActor (HADashboardValue) -> Void = { message in
                continuation.yield(message)
                if name == .assistPipelineRun, Self.endsPipelineRun(message) {
                    continuation.finish()
                }
            }
            let lost: @MainActor () -> Void = {
                Current.Log.info("Dashboard: the connection dropped during \(name.rawValue)")
                continuation.finish()
            }
            let token = name.startsOnServer
                ? connection.subscribeOnce(to: name, data: fields, failed: failed, lost: lost, handler: handler)
                : connection.subscribe(to: name, data: fields, failed: failed, handler: handler)
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Whether a run's message is its last: the server says nothing more of a run that ended.
    nonisolated static func endsPipelineRun(_ message: HADashboardValue) -> Bool {
        message["type"]?.stringValue.flatMap(PipelineRunEventType.init(rawValue:)) == .runEnd
    }
}
