import Foundation
import PromiseKit
import Shared
import WebKit

enum WKUserContentControllerMessage: String, CaseIterable {
    case externalBus
    case updateThemeColors
    case updateThemeVariables
    case getExternalAuth
    case revokeExternalAuth
    case logError
    case frontendRestored
}

final class WebViewScriptMessageHandler: NSObject, WKScriptMessageHandler {
    /// External bus messages held while the app is in the background and handed over once it is active,
    /// rather than dropped. The frontend waits for its `config/get` reply before it asks for a token, so a
    /// page that loads in the background never connects without it, and the connection reports are what
    /// take the stand-by loader down.
    private static let externalBusMessagesDeferredInBackground: Set<WebViewExternalBusMessage> = [
        .configGet,
        .connectionStatus,
        .frontendLoaded,
    ]

    weak var webView: WebViewControllerProtocol?
    var isAppInBackground: @MainActor () -> Bool = { ApplicationState.current == .background }

    private var deferredExternalBusMessages: [[String: Any]] = []
    private var deferredGetExternalAuth: [String: Any]?

    @MainActor func userContentController(
        _ userContentController: WKUserContentController,
        didReceive message: WKScriptMessage
    ) {
        guard let messageBody = message.body as? [String: Any] else {
            Current.Log.error("received message for \(message.name) but of type: \(type(of: message.body))")
            return
        }

        let messageType = messageBody["type"] as? String ?? "unknown"
        Current.Log.verbose("message \(message.name) type \(messageType) keys \(messageBody.count)")

        handle(messageName: message.name, messageBody: messageBody)
    }

    @MainActor func handle(messageName: String, messageBody: [String: Any]) {
        guard !isAppInBackground() else {
            if let type = Self.typeDeferredInBackground(messageName: messageName, messageBody: messageBody) {
                Current.Log.verbose("Deferring external bus message \(type) until app is active")
                // Only the latest of each matters: an older page is gone, and an older connection report is stale.
                deferredExternalBusMessages.removeAll { ($0["type"] as? String) == type }
                deferredExternalBusMessages.append(messageBody)
                return
            }
            if WKUserContentControllerMessage(rawValue: messageName) == .getExternalAuth {
                deferGetExternalAuth(messageBody)
                return
            }
            Current.Log.verbose("Ignoring WKUserContentController message \(messageName) because app is in background")
            return
        }

        // Anything held back while in the background was sent first, so it is handled first.
        deliverDeferredMessages()

        switch WKUserContentControllerMessage(rawValue: messageName) {
        case .externalBus:
            handleExternalBus(messageBody)
        case .updateThemeColors:
            handleUpdateThemeColors(messageBody)
        case .updateThemeVariables:
            handleUpdateThemeVariables(messageBody)
        case .getExternalAuth:
            handleGetExternalAuth(messageBody)
        case .revokeExternalAuth:
            handleRevokeExternalAuth(messageBody)
        case .logError:
            handleLogError(messageBody)
        case .frontendRestored:
            webView?.handleFrontendRestoredFromPageCache()
        default:
            Current.Log.error("unknown message: \(messageName)")
        }
    }

    /// Handle theme changes from frontend, updating local cache and UI
    private func handleThemeUpdate(_ messageBody: [String: Any]) {
        #if os(macOS)
        guard let appearance = webView?.effectiveAppearance else {
            let message = "WebViewController missing appearance for theme update"
            Current.Log.error(message)
            assertionFailure(message)
            return
        }

        ThemeColors.updateCache(with: messageBody, for: appearance)
        #else
        guard let traitCollection = webView?.traitCollection else {
            let message = "WebViewController missing traitCollection for theme update"
            Current.Log.error(message)
            assertionFailure(message)
            return
        }

        ThemeColors.updateCache(with: messageBody, for: traitCollection)
        #endif
        webView?.styleUI(publishesThemedStatusBar: true)
    }

    /// Handles externalBus messages by passing them to the webViewExternalMessageHandler.
    private func handleExternalBus(_ messageBody: [String: Any]) {
        webView?.webViewExternalMessageHandler.handleExternalMessage(messageBody)
    }

    /// Hands over the external bus messages held back while the app was in the background, in the order the
    /// frontend last sent each of them.
    @MainActor func deliverDeferredMessages() {
        guard !isAppInBackground() else { return }

        if !deferredExternalBusMessages.isEmpty {
            let messages = deferredExternalBusMessages
            deferredExternalBusMessages = []
            Current.Log.info("Delivering \(messages.count) external bus messages received in the background")
            for message in messages {
                handleExternalBus(message)
            }
        }

        if let getExternalAuth = deferredGetExternalAuth {
            deferredGetExternalAuth = nil
            Current.Log.info("Answering getExternalAuth received in the background")
            handleGetExternalAuth(getExternalAuth)
        }
    }

    private func deferGetExternalAuth(_ messageBody: [String: Any]) {
        guard messageBody["callback"] is String else {
            Current.Log.error("getExternalAuth message without a string callback name")
            return
        }
        Current.Log.verbose("Deferring getExternalAuth until app is active")
        let force = (deferredGetExternalAuth?["force"] as? Bool ?? false) || (messageBody["force"] as? Bool ?? false)
        var latest = messageBody
        latest["force"] = force
        deferredGetExternalAuth = latest
    }

    private static func typeDeferredInBackground(messageName: String, messageBody: [String: Any]) -> String? {
        guard WKUserContentControllerMessage(rawValue: messageName) == .externalBus,
              let type = messageBody["type"] as? String,
              let message = WebViewExternalBusMessage(rawValue: type),
              externalBusMessagesDeferredInBackground.contains(message) else {
            return nil
        }
        return type
    }

    /// Updates the theme colors based on the message body.
    private func handleUpdateThemeColors(_ messageBody: [String: Any]) {
        handleThemeUpdate(messageBody)
    }

    /// Persists the whole set of CSS custom properties the frontend resolved, so native screens can be
    /// drawn in the user's configured colors. Separate from `updateThemeColors`, which carries only the
    /// handful the status bar needs and is what keeps that path working if this one ever fails.
    private func handleUpdateThemeVariables(_ messageBody: [String: Any]) {
        guard let server = webView?.server, let isDarkAppearance = webView?.isDarkAppearance else {
            Current.Log.error("Received theme variables with no web view to attribute them to")
            return
        }
        let serverId = server.identifier.rawValue
        guard let capture = FrontendThemeCaptureMessage(
            messageBody: messageBody,
            serverId: serverId,
            fallbackAppearance: isDarkAppearance ? .dark : .light,
            capturedAt: Current.date()
        ) else {
            Current.Log.error("Received a theme variables message with nothing worth storing")
            return
        }

        // Several hundred rows in one transaction is too much to put on the main thread, and it can
        // straddle a backgrounding, so it goes through the protected-work path like the other bulk writes.
        AppDatabaseSuspension.performProtectedWork(named: .frontendThemeSave) {
            Current.frontendTheme().store(capture.variables, for: serverId, appearance: capture.appearance)
        }
    }

    /// Retrieves an authentication token for the web view and invokes a JavaScript callback with the result.
    private func handleGetExternalAuth(_ messageBody: [String: Any]) {
        guard let callbackName = messageBody["callback"] as? String, let server = webView?.server else { return }
        let force = messageBody["force"] as? Bool ?? false

        Current.Log.verbose("getExternalAuth called, forced: \(force)")

        firstly {
            Current.api(for: server)?.tokenManager
                .authDictionaryForWebView(forceRefresh: force) ??
                .init(error: HomeAssistantAPI.APIError.noAPIAvailable)
        }.done { [weak self] dictionary in
            let jsonData = try? JSONSerialization.data(withJSONObject: dictionary)
            if let jsonString = String(data: jsonData!, encoding: .utf8) {
                let script = "\(callbackName)(true, \(jsonString))"
                self?.webView?.evaluateJavaScript(script, completion: { result, error in
                    if let error {
                        Current.Log.error("Failed to trigger getExternalAuth callback: \(error)")
                    }
                    Current.Log.verbose("Success on getExternalAuth callback: \(String(describing: result))")
                })
            }
        }.catch { [weak self] error in
            self?.sendGetExternalAuthFailure(callbackName: callbackName)
            // The frontend swallows the rejection and retries, so without this the failure would stay
            // invisible and the stand-by loader would spin forever.
            self?.webView?.handleExternalAuthFailure(error: error)
            Current.Log.error("Failed to authenticate webview: \(error)")
        }
    }

    /// Rejects a getExternalAuth request so the frontend can clear its pending token promise and retry.
    private func sendGetExternalAuthFailure(callbackName: String) {
        webView?.evaluateJavaScript("\(callbackName)(false, 'Token unavailable')") { _, error in
            if let error {
                Current.Log.error("Failed to trigger getExternalAuth callback: \(error)")
            }
        }
    }

    /// Revokes the current authentication token and informs the web view via a JavaScript callback.
    ///
    /// The server itself stays registered: logging out only invalidates the credentials, so the user is
    /// asked to log in again instead of losing the server and everything configured against it
    /// (widgets, watch and CarPlay items, sensors, notification registration).
    private func handleRevokeExternalAuth(_ messageBody: [String: Any]) {
        guard let callbackName = messageBody["callback"], let server = webView?.server else { return }

        Current.Log.warning("Revoking access token")

        firstly {
            Current.api(for: server)?.tokenManager
                .revokeToken() ?? .init(error: HomeAssistantAPI.APIError.noAPIAvailable)
        }.done { [weak self, server] _ in
            let script = "\(callbackName)(true)"

            Current.Log.verbose("Running revoke external auth callback \(script)")

            self?.webView?.evaluateJavaScript(script) { _, error in
                if let error {
                    Current.Log.error("Failed calling sign out callback: \(error)")
                }

                Current.Log.verbose("Successfully informed web client of log out.")
                self?.requireLogin(for: server)
            }
        }.catch { error in
            Current.Log.error("Failed to revoke token: \(error)")
        }
    }

    /// Drops the connection the revoked token was driving and surfaces the logged-out state. The
    /// tokens are dead from the revocation on, so they are marked as such: without that, the app and
    /// the frontend keep re-sending them, which Home Assistant logs as invalid auth and eventually
    /// answers with an IP ban.
    ///
    /// The model manager is deliberately left subscribed. Its subscriptions are established once at
    /// launch and never re-established, and they cover every server, so unsubscribing here would kill
    /// model syncing app-wide until the next launch — for the other servers immediately, and for this
    /// one even after a successful log in. Disconnecting is enough: HAKit restores the subscriptions
    /// when re-authentication reconnects.
    private func requireLogin(for server: Server) {
        // The web view is put into the logged-out state first: invalidating the token writes to the
        // server, and the observers watching it re-evaluate which URL should be loaded. They have to
        // find the log out already recorded, or they navigate straight back into the server.
        webView?.showLoggedOutState()

        let api = Current.api(for: server)
        api?.tokenManager.handleTokenRevoked()
        api?.connection.disconnect()
    }

    private func handleLogError(_ messageBody: [String: Any]) {
        Current.Log.error("WebView error: \(messageBody.description.replacingOccurrences(of: "\n", with: " "))")
    }
}
