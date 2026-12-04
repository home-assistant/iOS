import Shared
import UIKit

// MARK: - Untrusted server certificate

extension WebViewController {
    /// Records the server certificate behind a failed load when the failure is that this device doesn't trust
    /// it, so the empty state the failure goes on to show offers to trust it rather than a retry.
    func recordUntrustedServerCertificateIfNeeded(for error: Error) {
        guard let trust = SecurityExceptions.untrustedServerTrust(in: error) else { return }
        Current.Log.error("Load failed over an untrusted server certificate: \(error)")
        untrustedServerTrust = trust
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
        guard let untrustedServerTrust else { return }
        let alert = UIAlertController(
            title: L10n.Onboarding.ConnectionTestResult.CertificateError.title,
            message: ServerCertificateTrustMessage.make(
                reasons: latestLoadError.map { [$0] } ?? [],
                trust: untrustedServerTrust
            ),
            preferredStyle: .alert
        )
        alert.addAction(UIAlertAction(
            title: L10n.Onboarding.ConnectionTestResult.CertificateError.actionTrust,
            style: .destructive,
            handler: { [weak self] _ in self?.trustUntrustedServerCertificate() }
        ))
        alert.addAction(UIAlertAction(
            title: L10n.Onboarding.ConnectionTestResult.CertificateError.actionDontTrust,
            style: .cancel
        ))
        presentAlertController(controller: alert, animated: true)
    }

    /// Stores an exception for the server's certificate and reloads the frontend with it.
    func trustUntrustedServerCertificate() {
        guard let trust = untrustedServerTrust else { return }
        Current.Log.info("Trusting the server certificate of \(server.identifier) from the empty state")
        server.update { info in
            info.connection.securityExceptions.add(for: trust)
        }

        untrustedServerTrust = nil
        connectionState = .unknown
        overlayState?.connectionState = .unknown
        hideEmptyState()
        refresh()
    }
}
