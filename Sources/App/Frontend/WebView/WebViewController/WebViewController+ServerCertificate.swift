import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif

// MARK: - Untrusted server certificate

extension WebViewController {
    /// Records the server certificate behind a failed load when the failure is that this device doesn't trust
    /// it, so the empty state the failure goes on to show offers to trust it rather than a retry. Every failure
    /// replaces it: one for another reason, at another address say, must not keep offering an old certificate.
    func recordUntrustedServerCertificateIfNeeded(for error: Error) {
        untrustedServerTrust = SecurityExceptions.untrustedServerTrust(in: error)
        if untrustedServerTrust != nil {
            Current.Log.error("Load failed over an untrusted server certificate: \(error)")
        }
    }

    func rememberCertificateSettingsForIssue() {
        certificateSettingsForIssue = (
            server.info.connection.clientCertificate,
            server.info.connection.securityExceptions
        )
    }

    /// Whether the server's client certificate or trusted certificates changed since the certificate problem
    /// was recorded, which may have fixed it.
    var certificateSettingsChangedSinceIssue: Bool {
        guard let certificateSettingsForIssue else { return false }
        return certificateSettingsForIssue.clientCertificate != server.info.connection.clientCertificate
            || certificateSettingsForIssue.securityExceptions != server.info.connection.securityExceptions
    }

    /// Primary action of the certificate empty states: trusting the server's certificate comes first, since a
    /// server that also requires a client certificate only asks for it once the handshake gets that far.
    func resolveCertificateIssue() {
        if untrustedServerTrust != nil {
            presentServerCertificateTrustConfirmation()
        } else {
            presentClientCertificateImport()
        }
    }

    /// Asks for confirmation before trusting, with the reason the system turned the certificate down and the
    /// certificate's details to check it against, as onboarding does.
    func presentServerCertificateTrustConfirmation() {
        guard let alert = makeServerCertificateTrustAlert() else { return }
        #if os(macOS)
        alert.present(on: view.window)
        #else
        presentAlertController(controller: alert.makeAlertController(), animated: true)
        #endif
    }

    /// The confirmation for the pending certificate. Trusting from it trusts the certificate it shows, never
    /// one that replaced it while the alert was open.
    func makeServerCertificateTrustAlert() -> AppAlert? {
        guard let shownTrust = untrustedServerTrust else { return nil }
        return AppAlert(
            title: L10n.Onboarding.ConnectionTestResult.CertificateError.title,
            message: ServerCertificateTrustMessage.make(
                reasons: latestLoadError.map { [$0] } ?? [],
                trust: shownTrust
            ),
            actions: [
                .init(
                    title: L10n.Onboarding.ConnectionTestResult.CertificateError.actionTrust,
                    style: .destructive,
                    handler: { [weak self] in self?.trustServerCertificate(shownTrust) }
                ),
                .init(
                    title: L10n.Onboarding.ConnectionTestResult.CertificateError.actionDontTrust,
                    style: .cancel
                ),
            ]
        )
    }

    /// Stores an exception for the server's certificate and reloads the frontend with it. Ignored when `trust`
    /// is no longer the pending certificate: the user approved that one, not whatever replaced it.
    func trustServerCertificate(_ trust: SecTrust) {
        guard let untrustedServerTrust, untrustedServerTrust === trust else {
            Current.Log.info("Not trusting a server certificate that is no longer the pending one")
            return
        }
        Current.Log.info("Trusting the server certificate of \(server.identifier) from the empty state")
        server.update { info in
            info.connection.securityExceptions.add(for: trust)
        }

        self.untrustedServerTrust = nil
        connectionState = .unknown
        overlayState?.connectionState = .unknown
        hideEmptyState()
        refresh()
    }
}
