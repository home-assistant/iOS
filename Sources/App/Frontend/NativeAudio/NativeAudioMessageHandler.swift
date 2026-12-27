import Combine
import HAKit
import Shared
import UIKit
@preconcurrency import WebKit

@MainActor
final class NativeAudioMessageHandler: NSObject, WKScriptMessageHandlerWithReply {
    private struct Subscription {
        weak var webView: WKWebView?
        let frame: WKFrameInfo
        let origin: NativeAudioOrigin
        let owner: String
    }

    private let server: Server
    private let webSession: NativeAudioWebSession
    private let player: NativeAudioPlayer
    private weak var presenter: UIViewController?
    private var allowedOrigins: Set<NativeAudioOrigin> = []
    private var subscriptions: [String: Subscription] = [:]
    private var generation = UUID()
    private var remoteGeneration = UUID()
    private var consent: (id: UUID, continuation: CheckedContinuation<Bool, Never>)?
    private weak var consentAlert: UIAlertController?
    private var stateSubscription: AnyCancellable?
    private var connectionSubscription: AnyCancellable?
    private var remoteSession: (owner: String, id: String)?

    init(server: Server, webSession: NativeAudioWebSession, presenter: UIViewController, player: NativeAudioPlayer) {
        self.server = server
        self.webSession = webSession
        self.presenter = presenter
        self.player = player
        super.init()
        self.stateSubscription = player.changes.sink { [weak self] change in
            self?.notify(state: change.state, owner: change.owner)
        }
    }

    func resetPage() {
        generation = UUID()
        connectionSubscription = nil
        remoteSession = nil
        allowedOrigins.removeAll()
        subscriptions.removeAll()
        consent?.continuation.resume(returning: false)
        consent = nil
        consentAlert?.dismiss(animated: false)
    }

    func revokeRemoteControl() {
        remoteGeneration = UUID()
        remoteSession = nil
        NativeAudioRemoteController.shared.revoke()
    }

    func ensureRemoteControl(for webView: WKWebView) {
        guard !Current.isCatalyst,
              Current.settingsStore.preferNativeAudioPlayer,
              Current.settingsStore.allowHomeAssistantPlaybackControl,
              let url = webView.url,
              let origin = NativeAudioOrigin(url: url),
              ServerOriginValidator(server: server).isAllowedOrigin(
                  scheme: origin.url.scheme ?? "",
                  host: origin.url.host ?? "",
                  port: origin.url.port
              ) else {
            return
        }
        let pageGeneration = generation
        let remoteTicket = remoteGeneration
        let owner = "\(server.identifier.rawValue)|\(origin.value)"
        if let connection = Current.api(for: server)?.connection {
            connectionSubscription = NotificationCenter.default
                .publisher(for: HAConnectionState.didTransitionToStateNotification, object: connection)
                .receive(on: DispatchQueue.main)
                .sink { [weak self, weak webView, weak connection] _ in
                    guard let self, let webView, let connection, pageGeneration == generation,
                          let remoteSession, remoteSession.owner == owner,
                          player.owner == owner,
                          player.snapshot(for: owner)["session_id"] as? String == remoteSession.id,
                          validTopPage(webView) else { return }
                    if case .ready = connection.state {
                        ensureRemoteControl(for: webView)
                    } else {
                        NativeAudioRemoteController.shared.revoke()
                    }
                }
        }
        Task { @MainActor [weak self, weak webView] in
            guard let self, let webView else { return }
            let context = await webSession.context(server: server, origin: origin, webView: webView)
            guard pageGeneration == generation, remoteTicket == remoteGeneration,
                  !Current.isCatalyst,
                  Current.settingsStore.preferNativeAudioPlayer,
                  Current.settingsStore.allowHomeAssistantPlaybackControl,
                  validTopPage(webView) else {
                return
            }
            do {
                let state = try player.ensureRemoteSession(owner: owner, context: context)
                guard let sessionID = state["session_id"] as? String else {
                    throw NativeAudioPlayer.Failure(code: "stale_session")
                }
                remoteSession = (owner, sessionID)
                try await NativeAudioRemoteController.shared.authorize(
                    owner: owner, sessionID: sessionID,
                    transport: NativeAudioServerTransport(server: server)
                )
            } catch {
                Current.Log.warning("Native audio remote control could not connect: \(error)")
            }
        }
    }

    func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage,
        replyHandler: @escaping (Any?, String?) -> Void
    ) {
        Task { @MainActor in
            do {
                let result = try await handle(message)
                replyHandler(["success": true, "result": result], nil)
            } catch {
                let code: String
                switch error {
                case let error as NativeAudioPlayer.Failure: code = error.code
                case let error as NativeAudioQueueError: code = error.rawValue
                case let error as NativeAudioRequest.Failure: code = error.rawValue
                default: code = "invalid_request"
                }
                Current.Log.warning("Native audio request rejected: \(code)")
                replyHandler([
                    "success": false,
                    "error": ["code": code, "message": Self.errorMessage(for: code)],
                ], nil)
            }
        }
    }

    private static func errorMessage(for code: String) -> String {
        switch code {
        case "permission_denied", "permission_required":
            L10n.NativeAudio.permissionRequiredError
        case "user_interaction_required":
            L10n.NativeAudio.userInteractionRequiredError
        case "remote_control_disabled":
            L10n.NativeAudio.remoteControlDisabledError
        default:
            L10n.NativeAudio.playbackError
        }
    }

    private func handle(_ message: WKScriptMessage) async throws -> [String: Any] {
        let pageGeneration = generation
        guard let webView = message.webView, validTopPage(webView),
              let body = message.body as? [String: Any],
              let documentID = body["document_id"] as? String, UUID(uuidString: documentID) != nil,
              let origin = NativeAudioOrigin(
                  scheme: message.frameInfo.securityOrigin.protocol,
                  host: message.frameInfo.securityOrigin.host,
                  port: message.frameInfo.securityOrigin.port
              ), let requestURL = message.frameInfo.request.url,
              NativeAudioOrigin(url: requestURL) == origin else {
            throw NativeAudioPlayer.Failure(code: "invalid_origin")
        }
        let trusted = isServer(origin)
        guard trusted || origin.url.scheme == "https" else {
            throw NativeAudioPlayer.Failure(code: "secure_context_required")
        }
        let request = try NativeAudioRequest(data: JSONSerialization.data(withJSONObject: body))
        let owner = "\(server.identifier.rawValue)|\(origin.value)"
        if case .capabilities = request { return ["version": 1, "queue": true, "remote_control": true] }
        if case .authorize = request {
            try await authorizeIfNeeded(origin, trusted: trusted)
            try await checkDocument(webView, frame: message.frameInfo, documentID: documentID)
            guard pageGeneration == generation else { throw NativeAudioPlayer.Failure(code: "superseded") }
            subscriptions[documentID] = Subscription(
                webView: webView, frame: message.frameInfo, origin: origin, owner: owner
            )
            return player.snapshot(for: owner)
        }
        if case let .replace(queue, autoplay) = request {
            try await authorizeIfNeeded(
                origin, trusted: trusted, takingOver: player.owner != nil && player.owner != owner
            )
            guard pageGeneration == generation else { throw NativeAudioPlayer.Failure(code: "superseded") }
            let ticket = player.reserveReplacement()
            let context = await webSession.context(server: server, origin: origin, webView: webView)
            try await checkDocument(webView, frame: message.frameInfo, documentID: documentID)
            guard pageGeneration == generation else { throw NativeAudioPlayer.Failure(code: "superseded") }
            subscriptions[documentID] = Subscription(
                webView: webView, frame: message.frameInfo, origin: origin, owner: owner
            )
            return try player.replace(queue, owner: owner, context: context, autoplay: autoplay, ticket: ticket)
        }
        guard trusted || allowedOrigins.contains(origin) else {
            if case .state = request { return player.snapshot(for: "") }
            throw NativeAudioPlayer.Failure(code: "permission_required")
        }
        subscriptions[documentID] = Subscription(
            webView: webView, frame: message.frameInfo, origin: origin, owner: owner
        )
        switch request {
        case .authorizeRemote, .revokeRemote:
            return try await handleRemote(
                request, owner: owner, webView: webView, frame: message.frameInfo, documentID: documentID
            )
        default:
            return try await player.handle(request, owner: owner)
        }
    }

    private func handleRemote(
        _ request: NativeAudioRequest, owner: String, webView: WKWebView,
        frame: WKFrameInfo, documentID: String
    ) async throws -> [String: Any] {
        let pageGeneration = generation
        let remoteTicket = remoteGeneration
        guard player.owner == owner else { throw NativeAudioPlayer.Failure(code: "not_owner") }
        switch request {
        case .authorizeRemote:
            guard !Current.isCatalyst,
                  Current.settingsStore.preferNativeAudioPlayer,
                  Current.settingsStore.allowHomeAssistantPlaybackControl else {
                throw NativeAudioPlayer.Failure(code: "remote_control_disabled")
            }
            guard let sessionID = player.snapshot(for: owner)["session_id"] as? String else {
                throw NativeAudioPlayer.Failure(code: "stale_session")
            }
            try await checkDocument(webView, frame: frame, documentID: documentID)
            guard pageGeneration == generation, remoteTicket == remoteGeneration else {
                throw NativeAudioPlayer.Failure(code: "superseded")
            }
            guard !Current.isCatalyst,
                  Current.settingsStore.preferNativeAudioPlayer,
                  Current.settingsStore.allowHomeAssistantPlaybackControl else {
                throw NativeAudioPlayer.Failure(code: "remote_control_disabled")
            }
            remoteSession = (owner, sessionID)
            try await NativeAudioRemoteController.shared.authorize(
                owner: owner, sessionID: sessionID, transport: NativeAudioServerTransport(server: server)
            )
            return player.snapshot(for: owner)
        case .revokeRemote:
            revokeRemoteControl()
            return player.snapshot(for: owner)
        default:
            throw NativeAudioRequest.Failure.unsupportedCommand
        }
    }

    private func authorizeIfNeeded(
        _ origin: NativeAudioOrigin, trusted: Bool, takingOver: Bool = false
    ) async throws {
        if !trusted, !allowedOrigins.contains(origin) || takingOver { try await authorize(origin) }
    }

    private func authorize(_ origin: NativeAudioOrigin) async throws {
        try await requestConsent(
            title: L10n.NativeAudio.permissionTitle, message: L10n.NativeAudio.permissionMessage(origin.value)
        )
        allowedOrigins.insert(origin)
    }

    private func requestConsent(title: String, message: String) async throws {
        let pageGeneration = generation
        guard let presenter, presenter.viewIfLoaded?.window != nil,
              presenter.presentedViewController == nil, consent == nil,
              UIApplication.shared.applicationState == .active else {
            throw NativeAudioPlayer.Failure(code: "user_interaction_required")
        }
        let accepted = await withCheckedContinuation { continuation in
            let id = UUID()
            consent = (id, continuation)
            let alert = UIAlertController(
                title: title,
                message: message,
                preferredStyle: .alert
            )
            consentAlert = alert
            alert.addAction(UIAlertAction(title: L10n.NativeAudio.permissionDeny, style: .cancel) { [weak self] _ in
                self?.finishConsent(id: id, accepted: false)
            })
            alert.addAction(UIAlertAction(title: L10n.NativeAudio.permissionAllow, style: .default) { [weak self] _ in
                self?.finishConsent(id: id, accepted: true)
            })
            presenter.present(alert, animated: true)
        }
        guard accepted else { throw NativeAudioPlayer.Failure(code: "permission_denied") }
        guard pageGeneration == generation else { throw NativeAudioPlayer.Failure(code: "superseded") }
    }

    private func finishConsent(id: UUID, accepted: Bool) {
        guard consent?.id == id else { return }
        consent?.continuation.resume(returning: accepted)
        consent = nil
    }

    private func checkDocument(_ webView: WKWebView, frame: WKFrameInfo, documentID: String) async throws {
        let result = try await webView.callAsyncJavaScript(
            "return window.companionAudio?.documentID === documentID;",
            arguments: ["documentID": documentID], in: frame, contentWorld: .page
        )
        guard result as? Bool == true, validTopPage(webView) else {
            throw NativeAudioPlayer.Failure(code: "superseded")
        }
    }

    private func isServer(_ origin: NativeAudioOrigin) -> Bool {
        ServerOriginValidator(server: server).isAllowedOrigin(
            scheme: origin.url.scheme ?? "", host: origin.url.host ?? "", port: origin.url.port
        )
    }

    private func validTopPage(_ webView: WKWebView) -> Bool {
        guard let url = webView.url, let origin = NativeAudioOrigin(url: url) else { return false }
        return isServer(origin)
    }

    func notify(state: [String: Any], owner: String) {
        guard UIApplication.shared.applicationState == .active else { return }
        for (documentID, subscription) in subscriptions where subscription.owner == owner {
            guard let webView = subscription.webView, validTopPage(webView) else {
                subscriptions.removeValue(forKey: documentID)
                continue
            }
            webView.callAsyncJavaScript(
                """
                if (new URL(origin).origin !== location.origin ||
                    window.companionAudio?.documentID !== documentID) return false;
                window.dispatchEvent(new CustomEvent("companion-native-audio-state", {
                  detail: { document_id: documentID, state }
                }));
                return true;
                """,
                arguments: ["origin": subscription.origin.value, "documentID": documentID, "state": state],
                in: subscription.frame, in: .page
            ) { [weak self] result in
                Task { @MainActor in
                    if case let .success(value) = result, value as? Bool == true { return }
                    self?.subscriptions.removeValue(forKey: documentID)
                }
            }
        }
    }
}
