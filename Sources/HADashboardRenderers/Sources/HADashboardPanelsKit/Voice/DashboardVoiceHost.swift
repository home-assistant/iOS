import HADashboardUIKit
import SwiftUI

/// What the voice assistants' and Home Assistant Cloud's pages need from the app that shows them,
/// beyond what every page does.
@MainActor
public protocol DashboardVoiceHost: DashboardPanelsHost {
    /// Reads what the pages show, or asks the server to do what they offer: a WebSocket command or
    /// a call to the REST API, as the request says. The server's answer (`null` for a request
    /// that answers nothing), or what it said went wrong.
    ///
    /// What ``VoiceServerRequest/carriesSecret`` is sent with is never written to a log.
    func voice(_ request: VoiceServerRequest) async -> Result<HADashboardValue, DashboardPanelError>

    /// Asks one of Home Assistant Cloud's account calls (signing in, signing up, resetting a
    /// password): as ``voice(_:)``, but what the server refused with keeps its `code`
    /// (`mfarequired`, `usernotfound`, `alreadyconnectederror`…), which the forms act on. A host
    /// that says nothing else answers with ``voice(_:)`` and no code.
    func cloudAccount(_ request: VoiceServerRequest) async -> Result<HADashboardValue, VoiceServerError>

    /// What the server sends for a subscription, message by message, until it ends it or the
    /// stream is let go, which unsubscribes.
    func voiceEvents(_ subscription: VoiceServerSubscription) -> AsyncStream<HADashboardValue>

    /// Starts a conversation with an assistant, in the app's own Assist (the frontend's voice
    /// command dialog): the preferred one when `pipelineId` is `nil`.
    func startConversation(pipelineId: String?)
}

public extension DashboardVoiceHost {
    func voiceEvents(_ subscription: VoiceServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { $0.finish() }
    }

    func cloudAccount(_ request: VoiceServerRequest) async -> Result<HADashboardValue, VoiceServerError> {
        await voice(request).mapError { VoiceServerError(message: $0.message) }
    }

    /// Reads an answer as a model; `nil` when the server could not be asked.
    func voice<Model>(_ request: VoiceServerRequest, _ read: (HADashboardValue) -> Model) async -> Model? {
        if case let .success(value) = await voice(request) {
            return read(value)
        }
        return nil
    }
}
