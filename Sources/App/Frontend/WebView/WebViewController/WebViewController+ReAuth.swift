import PromiseKit
import Shared
import SwiftUI

extension WebViewController: OnboardingStateObserver {
    /// Surfaces the re-authentication empty state when the server rejects this server's refresh
    /// token (e.g. HTTP 401 from `/auth/token` after the token was revoked server-side).
    /// `OnboardingStateObservation` may notify from a non-main thread, so hop to the main actor
    /// before touching the web view.
    nonisolated func onboardingStateDidChange(to state: OnboardingState) {
        guard case let .needed(.unauthenticated(serverId, code)) = state else { return }
        Task { @MainActor [weak self] in
            self?.showReAuthPopup(serverId: serverId, code: code)
        }
    }
}

extension WebViewController {
    /// Puts the web view into the logged-out state after the user signed out from the frontend. The
    /// server stays registered — only its credentials are gone — so the way back in is logging in
    /// again, the same flow a revoked token goes through.
    func showLoggedOutState() {
        Current.Log.info("User logged out of server \(server.identifier.rawValue), asking to log in again")

        didLogOut = true
        // The flag only stops attempts that have yet to start; one already running would still
        // navigate into the server when it resolves the URL it was awaiting.
        cancelActiveURLLoading()
        connectionState = .authInvalid
        overlayState?.connectionState = .authInvalid
        load(request: URLRequest(url: URL(string: "about:blank")!))
        showEmptyState()
    }

    func performReauthentication(
        using urlType: ConnectionInfo.URLType,
        reauthenticator: ServerReauthenticator = ServerReauthenticator()
    ) {
        let server = server
        Task { @MainActor [weak self] in
            var loginController: PlatformViewController?
            do {
                try await ServerReauthentication.signIn(
                    to: server,
                    using: urlType,
                    reauthenticator: reauthenticator
                ) { [weak self] viewModel in
                    // Taken down below instead, so the outcome waits for the page to be gone.
                    guard let self, let viewModel else { return }
                    let controller = PlatformHostingController(rootView: OnboardingAuthLoginView(
                        viewModel: viewModel,
                        style: .modal
                    ))
                    #if os(iOS)
                    controller.isModalInPresentation = true
                    #endif
                    present(controller, animated: true)
                    loginController = controller
                }
                await Self.dismiss(loginController)
                self?.handleReauthenticated()
            } catch {
                await Self.dismiss(loginController)
                if let pmkError = error as? PMKError, pmkError.isCancelled {
                    Current.Log.info("Re-authentication cancelled by user")
                    return
                }
                Current.Log.error("Re-authentication failed: \(error)")
                self?.showReauthFailureAlert(error: error)
            }
        }
    }

    private static func dismiss(_ controller: PlatformViewController?) async {
        guard let controller else { return }
        #if os(macOS)
        controller.dismissSheet()
        #else
        await withCheckedContinuation { continuation in
            controller.dismiss(animated: true) {
                continuation.resume()
            }
        }
        #endif
    }

    private func handleReauthenticated() {
        didLogOut = false
        connectionState = .unknown

        if let api = Current.api(for: server) {
            api.connection.disconnect()
            api.connection.connect()
        }

        hideEmptyState()
        refresh()

        Current.Log.info("Re-authentication successful, tokens updated and WebView refreshing")
    }

    /// The server was re-authenticated somewhere else (its settings), so leave a logged-out or
    /// auth-invalid state behind and reload the frontend, which may now belong to a different user.
    @objc func serverDidReauthenticate(_ notification: Notification) {
        guard let reauthenticatedServer = notification.object as? Server,
              reauthenticatedServer.identifier == server.identifier else { return }
        DispatchQueue.main.async { [self] in
            Current.Log.info("Server \(server.identifier.rawValue) re-authenticated, reloading its web view")
            didLogOut = false
            connectionState = .unknown
            hideEmptyState()
            refresh()
        }
    }

    private func showReauthFailureAlert(error: Error) {
        let alert = AppAlert(
            title: L10n.Alerts.AuthRequired.title,
            message: error.localizedDescription,
            actions: [.init(title: L10n.okLabel)]
        )
        #if os(macOS)
        alert.present(on: view.window)
        #else
        present(alert.makeAlertController(), animated: true)
        #endif
    }
}
