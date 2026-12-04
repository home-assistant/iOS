import Foundation
import PromiseKit
import Shared

@MainActor
final class ConnectionURLViewModel: ObservableObject {
    enum SaveError: LocalizedError {
        case lastURL
        case validation(String)

        var errorDescription: String? {
            switch self {
            case .lastURL:
                return L10n.Settings.ConnectionSection.Errors.cannotRemoveLastUrl
            case let .validation(message):
                return message
            }
        }

        var isFinal: Bool {
            switch self {
            case .lastURL, .validation:
                return true
            }
        }
    }

    let server: Server
    let urlType: ConnectionInfo.URLType

    @Published var url: String
    @Published var useCloud: Bool
    @Published var localPush: Bool
    @Published var ssids: [String]
    @Published var hardwareAddresses: [String]
    @Published var securityLevel: ConnectionSecurityLevel
    @Published var isChecking = false
    @Published var showError = false
    @Published var errorMessage = ""
    @Published var canCommitAnyway = false
    /// The URL check was turned down over a server certificate this device doesn't trust (a self-signed or
    /// private CA one), and the user is asked whether to trust it, as onboarding does.
    @Published var showServerTrustPrompt = false
    @Published var serverTrustMessage = ""
    /// The client certificate import, offered when the server asks for one (mTLS) and none is configured.
    @Published var clientCertificateRequest: OnboardingClientCertificateRequest?

    /// The import presented as a SwiftUI sheet. On Mac Catalyst, where SwiftUI sheet content doesn't receive
    /// mouse events reliably, it is presented as a UIKit form sheet instead (`clientCertificateFormSheetRequest`),
    /// as server re-authentication does. Dismissing the sheet cancels the import.
    var clientCertificateSheetRequest: OnboardingClientCertificateRequest? {
        get { Current.isCatalyst ? nil : clientCertificateRequest }
        set { if newValue == nil { clientCertificateRequest?.cancel() } }
    }

    var clientCertificateFormSheetRequest: OnboardingClientCertificateRequest? {
        Current.isCatalyst ? clientCertificateRequest : nil
    }

    /// Tells whether the server at a URL asks for a client certificate. Swapped in tests.
    var clientCertificateProbe: (URL) -> Promise<Bool> = OnboardingAuthStepClientCertificate
        .requiresClientCertificate(at:)
    private var pendingServerTrust: SecTrust?
    /// What the last Save was asked to do once it succeeds, for the checks the trust and import steps rerun.
    private var onSaveSuccess: () -> Void = {}

    init(server: Server, urlType: ConnectionInfo.URLType) {
        self.server = server
        self.urlType = urlType

        self.url = server.info.connection.address(for: urlType)?.absoluteString ?? ""
        self.useCloud = server.info.connection.useCloud
        self.localPush = server.info.connection.isLocalPushEnabled
        self.ssids = server.info.connection.internalSSIDs ?? []
        self.hardwareAddresses = server.info.connection.internalHardwareAddresses ?? []
        self.securityLevel = server.info.connection.connectionAccessSecurityLevel
    }

    /// Whether anything on the screen differs from what the server has, so Save only lights up when it will do
    /// something.
    var hasChanges: Bool {
        let connection = server.info.connection
        return url != (connection.address(for: urlType)?.absoluteString ?? "")
            || useCloud != connection.useCloud
            || localPush != connection.isLocalPushEnabled
            || ssids != (connection.internalSSIDs ?? [])
            || hardwareAddresses != (connection.internalHardwareAddresses ?? [])
            || securityLevel != connection.connectionAccessSecurityLevel
    }

    /// The security level only matters for a plain-HTTP internal URL, so the row follows the URL as it is typed.
    var showsSecurityLevel: Bool {
        guard urlType == .internal,
              let url = URL(string: url.trimmingCharacters(in: .whitespaces)) else { return false }
        return url.scheme?.lowercased() == "http"
    }

    var placeholder: String {
        switch urlType {
        case .internal:
            return L10n.Settings.ConnectionSection.InternalBaseUrl.placeholder
        case .external:
            return L10n.Settings.ConnectionSection.ExternalBaseUrl.placeholder
        case .remoteUI, .none:
            return ""
        }
    }

    func addSSID() {
        Task { [weak self] in
            let currentSSID = await Current.connectivity.currentWiFiSSID()
            guard let self else { return }
            if let currentSSID, !ssids.contains(currentSSID) {
                ssids.append(currentSSID)
            } else {
                ssids.append("")
            }
        }
    }

    func removeSSID(at index: Int) {
        ssids.remove(at: index)
    }

    func removeSSIDs(at offsets: IndexSet) {
        ssids.remove(atOffsets: offsets)
    }

    func addHardwareAddress() {
        Task { [weak self] in
            let currentAddress = await Current.connectivity.currentNetworkHardwareAddress()
            guard let self else { return }
            if let currentAddress, !hardwareAddresses.contains(currentAddress) {
                hardwareAddresses.append(currentAddress)
            } else {
                hardwareAddresses.append("")
            }
        }
    }

    func removeHardwareAddress(at index: Int) {
        hardwareAddresses.remove(at: index)
    }

    func removeHardwareAddresses(at offsets: IndexSet) {
        hardwareAddresses.remove(atOffsets: offsets)
    }

    func save(onSuccess: @escaping () -> Void) {
        let givenURL = url.isEmpty ? nil : URL(string: url)

        onSaveSuccess = onSuccess
        isChecking = true

        firstly { () -> Promise<Void> in
            try self.check(url: givenURL, useCloud: self.useCloud)

            if self.useCloud, let remoteURL = self.server.info.connection.address(for: .remoteUI) {
                return Current.webhooks.sendTest(server: self.server, baseURL: remoteURL)
            }

            if let givenURL, !self.useCloud {
                return Current.webhooks.sendTest(server: self.server, baseURL: givenURL)
            }

            return .value(())
        }.ensure {
            self.isChecking = false
        }.done {
            self.commit()
            onSuccess()
        }.catch { error in
            self.handleSaveFailure(error, url: self.useCloud ? nil : givenURL)
        }
    }

    /// Stores an exception for the certificate the user agreed to trust and checks the URL again.
    func trustServerCertificate() {
        guard let trust = pendingServerTrust else { return }
        pendingServerTrust = nil
        Current.Log.info("Trusting the server certificate of \(server.identifier) from its URL settings")
        server.update { info in
            info.connection.securityExceptions.add(for: trust)
        }
        save(onSuccess: onSaveSuccess)
    }

    func declineServerCertificate() {
        pendingServerTrust = nil
    }

    /// Stores the imported client certificate on the server and checks the URL again.
    func applyClientCertificate(_ certificate: ClientCertificate) {
        clientCertificateRequest = nil
        Current.Log.info("[mTLS] Imported client certificate for \(server.identifier): \(certificate.displayName)")
        server.update { info in
            info.connection.clientCertificate = certificate
        }
        save(onSuccess: onSaveSuccess)
    }

    /// Whether a failed check could be the server turning down a missing client certificate: the handshake
    /// failing or being dropped, or a proxy answering `400` once it completed without one. Other failures, a
    /// validation error or a server error say, are reported as they are.
    static func mightBeClientCertificateRefusal(_ error: Error) -> Bool {
        if WebhookManager.unacceptableStatusCode(of: error) == 400 {
            return true
        }
        let nsError = error as NSError
        let handshakeFailures: Set<URLError.Code> = [
            .clientCertificateRequired,
            .clientCertificateRejected,
            .secureConnectionFailed,
            .networkConnectionLost,
            .userCancelledAuthentication,
        ]
        return nsError.domain == NSURLErrorDomain && handshakeFailures.contains(URLError.Code(rawValue: nsError.code))
    }

    /// Turns a failed URL check into the step that fixes it, when there is one: trusting the server's
    /// certificate first, since nothing else gets through the handshake before it, then importing a client
    /// certificate for a server that asks for one. Anything else is reported as it is.
    private func handleSaveFailure(_ error: Error, url: URL?) {
        if let trust = SecurityExceptions.untrustedServerTrust(in: error) {
            pendingServerTrust = trust
            serverTrustMessage = ServerCertificateTrustMessage.make(reasons: [error], trust: trust)
            showServerTrustPrompt = true
            return
        }

        guard let url, url.scheme?.lowercased() == "https",
              server.info.connection.clientCertificate == nil,
              Self.mightBeClientCertificateRefusal(error) else {
            handleError(error)
            return
        }

        isChecking = true
        Task { @MainActor [weak self] in
            guard let self else { return }
            defer { isChecking = false }
            let requiresClientCertificate = await (try? clientCertificateProbe(url).asyncValue()) ?? false
            if requiresClientCertificate {
                clientCertificateRequest = OnboardingClientCertificateRequest(
                    onImport: { [weak self] in self?.applyClientCertificate($0) },
                    onCancel: { [weak self] in self?.clientCertificateRequest = nil }
                )
            } else {
                handleError(error)
            }
        }
    }

    private func check(url: URL?, useCloud: Bool) throws {
        // Validate hardware addresses
        if urlType.isAffectedByHardwareAddress {
            let pattern = "^[a-zA-Z0-9]{2}:[a-zA-Z0-9]{2}:[a-zA-Z0-9]{2}:[a-zA-Z0-9]{2}:[a-zA-Z0-9]{2}:[a-zA-Z0-9]{2}$"
            let regex = try? NSRegularExpression(pattern: pattern)

            for address in hardwareAddresses where !address.isEmpty {
                let range = NSRange(location: 0, length: address.utf16.count)
                if regex?.firstMatch(in: address, range: range) == nil {
                    throw SaveError.validation(L10n.Settings.ConnectionSection.InternalUrlHardwareAddresses.invalid)
                }
            }
        }

        // Check if removing last URL
        if url == nil {
            let existingInfo = server.info.connection
            let other: ConnectionInfo.URLType = urlType == .internal ? .external : .internal
            if existingInfo.address(for: other) == nil,
               !useCloud || !existingInfo.useCloud {
                throw SaveError.lastURL
            }
        }
    }

    func commitAnyway(onSuccess: @escaping () -> Void) {
        commit()
        onSuccess()
    }

    private func commit() {
        let givenURL = url.isEmpty ? nil : URL(string: url)

        server.update { info in
            info.connection.set(address: givenURL, for: urlType)
            info.connection.useCloud = useCloud
            info.connection.isLocalPushEnabled = localPush
            info.connection.internalSSIDs = ssids.filter { !$0.isEmpty }
            info.connection.internalHardwareAddresses = hardwareAddresses
                .map { $0.lowercased() }
                .filter { !$0.isEmpty }
            if urlType == .internal {
                info.connection.connectionAccessSecurityLevel = securityLevel
            }
        }
    }

    private func handleError(_ error: Error) {
        errorMessage = error.localizedDescription

        if let saveError = error as? SaveError {
            canCommitAnyway = !saveError.isFinal
        } else {
            canCommitAnyway = true
        }

        showError = true
    }
}
