import Foundation
@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

/// Holds the URL check behind Save open until the test answers it, so the state in between can be looked at.
private final class PendingSendTestWebhookManager: WebhookManager {
    private(set) var pendingCheck: Resolver<Void>?
    private(set) var checkCount = 0

    override func sendTest(server: Server, baseURL: URL) -> Promise<Void> {
        let (promise, seal) = Promise<Void>.pending()
        pendingCheck = seal
        checkCount += 1
        return promise
    }
}

/// Covers what the URL editor derives from its fields: when the security level row applies, when Save
/// has something to save, what a commit writes back, and how Save behaves while its URL check is out.
@Suite(.sharedState)
@MainActor
struct ConnectionURLViewModelTests {
    private func makeServer(internalURL: String?, securityLevel: ConnectionSecurityLevel = .mostSecure) -> Server {
        let info = ServerInfo(
            name: "Test Server",
            connection: .init(
                externalURL: URL(string: "https://external.example.com"),
                internalURL: internalURL.flatMap(URL.init(string:)),
                cloudhookURL: nil,
                remoteUIURL: nil,
                webhookID: "webhook-id",
                webhookSecret: nil,
                internalSSIDs: ["MyWifi"],
                internalHardwareAddresses: nil,
                isLocalPushEnabled: false,
                securityExceptions: .init(),
                connectionAccessSecurityLevel: securityLevel
            ),
            token: .init(accessToken: "token", refreshToken: "refresh", expiration: Date()),
            version: "2024.1"
        )
        return Server.fake(identifier: .init(rawValue: "test-server"), initial: info)
    }

    @Test func securityLevelRowOnlyForPlainHTTPInternalURL() {
        let server = makeServer(internalURL: "http://internal.example.com:8123")
        let internalViewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        #expect(internalViewModel.showsSecurityLevel)

        internalViewModel.url = "https://internal.example.com:8123"
        #expect(!internalViewModel.showsSecurityLevel)

        internalViewModel.url = "not a url"
        #expect(!internalViewModel.showsSecurityLevel)

        let externalViewModel = ConnectionURLViewModel(server: server, urlType: .external)
        externalViewModel.url = "http://external.example.com"
        #expect(!externalViewModel.showsSecurityLevel)
    }

    @Test func hasChangesFollowsEdits() {
        let server = makeServer(internalURL: "http://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        #expect(!viewModel.hasChanges)

        viewModel.ssids.append("OtherWifi")
        #expect(viewModel.hasChanges)
        viewModel.ssids.removeLast()
        #expect(!viewModel.hasChanges)

        viewModel.securityLevel = .lessSecure
        #expect(viewModel.hasChanges)
        viewModel.securityLevel = .mostSecure

        viewModel.localPush.toggle()
        #expect(viewModel.hasChanges)
        viewModel.localPush.toggle()

        viewModel.url = "http://other.example.com:8123"
        #expect(viewModel.hasChanges)
    }

    @Test func commitWritesSecurityLevelForInternalURLOnly() {
        let server = makeServer(internalURL: "http://internal.example.com:8123")

        let internalViewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        internalViewModel.securityLevel = .lessSecure
        internalViewModel.commitAnyway(onSuccess: {})
        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
        #expect(!internalViewModel.hasChanges)

        let externalViewModel = ConnectionURLViewModel(server: server, urlType: .external)
        externalViewModel.securityLevel = .undefined
        externalViewModel.commitAnyway(onSuccess: {})
        #expect(server.info.connection.connectionAccessSecurityLevel == .lessSecure)
    }

    /// `isChecking` is what keeps the editor sheet from closing, so it has to stay up for as long as the
    /// check is out and only drop once the error it produced is ready to show.
    @Test func saveStaysCheckingUntilTheURLCheckFailsThenOffersUseAnyway() async throws {
        let previousWebhooks = Current.webhooks
        let webhooks = PendingSendTestWebhookManager()
        Current.webhooks = webhooks
        defer { Current.webhooks = previousWebhooks }

        let server = makeServer(internalURL: "https://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .external)
        viewModel.url = "http://unreachable.example.com:8123"

        var didSave = false
        viewModel.save(onSuccess: { didSave = true })

        #expect(webhooks.pendingCheck != nil)
        try await Task.sleep(for: .milliseconds(50))
        #expect(viewModel.isChecking)
        #expect(!viewModel.showError)

        // PromiseKit clears `isChecking` and raises the error on separate main queue turns, so wait for the
        // error, which comes last.
        webhooks.pendingCheck?.reject(URLError(.timedOut))
        for _ in 0 ..< 100 where !viewModel.showError {
            try await Task.sleep(for: .milliseconds(10))
        }

        #expect(!viewModel.isChecking)
        #expect(viewModel.showError)
        #expect(viewModel.canCommitAnyway)
        #expect(!didSave)
        #expect(server.info.connection.address(for: .external) == URL(string: "https://external.example.com"))
    }

    // MARK: - Server and client certificates

    /// Waits for PromiseKit's main queue turns to settle the view model, failing after about 30 seconds.
    private func waitFor(_ condition: () -> Bool) async throws {
        for _ in 0 ..< 3000 where !condition() {
            try await Task.sleep(for: .milliseconds(10))
        }
    }

    /// A server behind a self-signed or private CA certificate fails the check before anything else can be
    /// learned about it, so Save asks to trust the certificate, as onboarding does, instead of offering to
    /// save a URL that can't connect. Trusting it stores the exception on the server and checks again.
    @Test func saveAsksToTrustAnUntrustedServerCertificateThenChecksAgain() async throws {
        let previousWebhooks = Current.webhooks
        let webhooks = PendingSendTestWebhookManager()
        Current.webhooks = webhooks
        defer { Current.webhooks = previousWebhooks }

        let server = makeServer(internalURL: "http://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        viewModel.url = "https://untrusted.example.com:8123"
        var probed = false
        viewModel.clientCertificateProbe = { _ in
            probed = true
            return .value(false)
        }

        var didSave = false
        viewModel.save(onSuccess: { didSave = true })
        webhooks.pendingCheck?.reject(UntrustedServerCertificateFixture.makeError())
        try await waitFor { viewModel.showServerTrustPrompt }

        #expect(viewModel.showServerTrustPrompt)
        #expect(!viewModel.serverTrustMessage.isEmpty)
        #expect(!viewModel.showError)
        #expect(!probed)
        #expect(!server.info.connection.securityExceptions.hasExceptions)

        viewModel.trustServerCertificate()

        #expect(server.info.connection.securityExceptions.hasExceptions)
        #expect(webhooks.checkCount == 2)
        webhooks.pendingCheck?.fulfill(())
        try await waitFor { didSave }

        #expect(didSave)
        #expect(server.info.connection.address(for: .internal) == URL(string: "https://untrusted.example.com:8123"))
    }

    @Test func decliningTheServerCertificateLeavesTheServerUntouched() async throws {
        let previousWebhooks = Current.webhooks
        let webhooks = PendingSendTestWebhookManager()
        Current.webhooks = webhooks
        defer { Current.webhooks = previousWebhooks }

        let server = makeServer(internalURL: "http://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        viewModel.url = "https://untrusted.example.com:8123"

        viewModel.save(onSuccess: {})
        webhooks.pendingCheck?.reject(UntrustedServerCertificateFixture.makeError())
        try await waitFor { viewModel.showServerTrustPrompt }

        viewModel.declineServerCertificate()
        viewModel.trustServerCertificate()

        #expect(!server.info.connection.securityExceptions.hasExceptions)
        #expect(webhooks.checkCount == 1)
        #expect(server.info.connection.address(for: .internal) == URL(string: "http://internal.example.com:8123"))
    }

    /// A server that requires a client certificate turns the check down in ways that don't name the
    /// certificate, so a failed HTTPS check asks the server whether it wants one before reporting the error.
    @Test func saveOffersAClientCertificateImportWhenTheServerAsksForOne() async throws {
        let previousWebhooks = Current.webhooks
        let webhooks = PendingSendTestWebhookManager()
        Current.webhooks = webhooks
        defer { Current.webhooks = previousWebhooks }

        let server = makeServer(internalURL: "http://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        viewModel.url = "https://mtls.example.com:8123"
        var probedURL: URL?
        viewModel.clientCertificateProbe = { url in
            probedURL = url
            return .value(true)
        }

        var didSave = false
        viewModel.save(onSuccess: { didSave = true })
        webhooks.pendingCheck?.reject(URLError(.secureConnectionFailed))
        try await waitFor { viewModel.clientCertificateRequest != nil }

        let request = try #require(viewModel.clientCertificateRequest)
        #expect(!viewModel.showError)
        #expect(probedURL == URL(string: "https://mtls.example.com:8123"))

        let certificate = ClientCertificate(keychainIdentifier: "test-identity", displayName: "Test client")
        request.complete(with: certificate)

        #expect(viewModel.clientCertificateRequest == nil)
        #expect(server.info.connection.clientCertificate == certificate)
        #expect(webhooks.checkCount == 2)
        webhooks.pendingCheck?.fulfill(())
        try await waitFor { didSave }
        #expect(didSave)
    }

    @Test func saveReportsTheFailureWhenTheServerDoesNotAskForAClientCertificate() async throws {
        let previousWebhooks = Current.webhooks
        let webhooks = PendingSendTestWebhookManager()
        Current.webhooks = webhooks
        defer { Current.webhooks = previousWebhooks }

        let server = makeServer(internalURL: "http://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        viewModel.url = "https://down.example.com:8123"
        viewModel.clientCertificateProbe = { _ in .value(false) }

        viewModel.save(onSuccess: {})
        webhooks.pendingCheck?.reject(URLError(.secureConnectionFailed))
        try await waitFor { viewModel.showError }

        #expect(viewModel.showError)
        #expect(viewModel.canCommitAnyway)
        #expect(viewModel.clientCertificateRequest == nil)
        #expect(!viewModel.isChecking)
    }

    /// Plain HTTP has no handshake to ask for a certificate in, so its failures are reported without a probe.
    @Test func saveDoesNotProbePlainHTTPURLsForAClientCertificate() async throws {
        let previousWebhooks = Current.webhooks
        let webhooks = PendingSendTestWebhookManager()
        Current.webhooks = webhooks
        defer { Current.webhooks = previousWebhooks }

        let server = makeServer(internalURL: "https://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        viewModel.url = "http://down.example.com:8123"
        var probed = false
        viewModel.clientCertificateProbe = { _ in
            probed = true
            return .value(true)
        }

        viewModel.save(onSuccess: {})
        webhooks.pendingCheck?.reject(URLError(.networkConnectionLost))
        try await waitFor { viewModel.showError }

        #expect(viewModel.showError)
        #expect(!probed)
    }

    @Test func cancellingTheClientCertificateImportLeavesTheServerUntouched() async throws {
        let previousWebhooks = Current.webhooks
        let webhooks = PendingSendTestWebhookManager()
        Current.webhooks = webhooks
        defer { Current.webhooks = previousWebhooks }

        let server = makeServer(internalURL: "http://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        viewModel.url = "https://mtls.example.com:8123"
        viewModel.clientCertificateProbe = { _ in .value(true) }

        viewModel.save(onSuccess: {})
        webhooks.pendingCheck?.reject(URLError(.networkConnectionLost))
        try await waitFor { viewModel.clientCertificateRequest != nil }

        try #require(viewModel.clientCertificateRequest).cancel()

        #expect(viewModel.clientCertificateRequest == nil)
        #expect(server.info.connection.clientCertificate == nil)
        #expect(webhooks.checkCount == 1)
    }

    /// Failures that can't be a server turning down a missing certificate are reported as they are, without
    /// asking the server whether it wants one.
    @Test func saveOnlyProbesFailuresThatCouldBeACertificateRefusal() async throws {
        let previousWebhooks = Current.webhooks
        let webhooks = PendingSendTestWebhookManager()
        Current.webhooks = webhooks
        defer { Current.webhooks = previousWebhooks }

        let server = makeServer(internalURL: "http://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        viewModel.url = "https://down.example.com:8123"
        var probed = false
        viewModel.clientCertificateProbe = { _ in
            probed = true
            return .value(true)
        }

        viewModel.save(onSuccess: {})
        webhooks.pendingCheck?.reject(WebhookError.unacceptableStatusCode(503))
        try await waitFor { viewModel.showError }

        #expect(viewModel.showError)
        #expect(!probed)
        #expect(viewModel.clientCertificateRequest == nil)
    }

    @Test func certificateRefusalsAreTheHandshakeFailuresAndAProxy400() {
        for code in [
            URLError.Code.clientCertificateRequired,
            .clientCertificateRejected,
            .secureConnectionFailed,
            .networkConnectionLost,
            .userCancelledAuthentication,
        ] {
            #expect(ConnectionURLViewModel.mightBeClientCertificateRefusal(URLError(code)))
        }
        #expect(ConnectionURLViewModel.mightBeClientCertificateRefusal(WebhookError.unacceptableStatusCode(400)))
        #expect(!ConnectionURLViewModel.mightBeClientCertificateRefusal(WebhookError.unacceptableStatusCode(503)))
        #expect(!ConnectionURLViewModel.mightBeClientCertificateRefusal(URLError(.timedOut)))
        #expect(!ConnectionURLViewModel.mightBeClientCertificateRefusal(
            ConnectionURLViewModel.SaveError.validation("Bad address")
        ))
    }

    /// Outside Mac Catalyst the import is a SwiftUI sheet, and dismissing it cancels the import.
    @Test func clientCertificateImportIsASheetOutsideMacCatalyst() {
        let server = makeServer(internalURL: "https://internal.example.com:8123")
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        var cancelled = false
        let request = OnboardingClientCertificateRequest(onImport: { _ in }, onCancel: { cancelled = true })
        viewModel.clientCertificateRequest = request

        #expect(viewModel.clientCertificateSheetRequest === request)
        #expect(viewModel.clientCertificateFormSheetRequest == nil)

        viewModel.clientCertificateSheetRequest = nil

        #expect(cancelled)
    }

    @Test func clientCertificateImportIsAFormSheetOnMacCatalyst() {
        let previousIsCatalyst = Current.isCatalyst
        Current.isCatalyst = true
        defer { Current.isCatalyst = previousIsCatalyst }
        let viewModel = ConnectionURLViewModel(server: makeServer(internalURL: nil), urlType: .internal)
        let request = OnboardingClientCertificateRequest(onImport: { _ in }, onCancel: {})
        viewModel.clientCertificateRequest = request

        #expect(viewModel.clientCertificateSheetRequest == nil)
        #expect(viewModel.clientCertificateFormSheetRequest === request)
    }

    // MARK: - Errors, networks and saving

    @Test func saveErrorsDescribeThemselvesAndAreFinal() {
        let errors: [ConnectionURLViewModel.SaveError] = [.lastURL, .validation("Bad address")]
        for error in errors {
            #expect(error.errorDescription?.isEmpty == false)
            #expect(error.isFinal)
        }
        #expect(ConnectionURLViewModel.SaveError.validation("Bad address").errorDescription == "Bad address")
    }

    @Test func onlyInternalAndExternalURLsHaveAPlaceholder() {
        let server = makeServer(internalURL: nil)
        #expect(!ConnectionURLViewModel(server: server, urlType: .internal).placeholder.isEmpty)
        #expect(!ConnectionURLViewModel(server: server, urlType: .external).placeholder.isEmpty)
        #expect(ConnectionURLViewModel(server: server, urlType: .remoteUI).placeholder.isEmpty)
    }

    /// Adding a network fills in the one the device is on, or an empty row to type into when it is
    /// already listed (or unknown); rows can be removed one by one or in bulk.
    @Test func networksAreAddedFromTheCurrentConnection() async {
        let connectivity = Current.connectivity
        let previousState = connectivity.currentNetworkState
        connectivity.currentNetworkState = { NetworkState(ssid: "Home Wi-Fi", hardwareAddress: "aa:bb:cc:dd:ee:ff") }
        defer { connectivity.currentNetworkState = previousState }

        let viewModel = ConnectionURLViewModel(server: makeServer(internalURL: nil), urlType: .internal)
        viewModel.ssids = []
        viewModel.addSSID()
        await waitUntil { viewModel.ssids == ["Home Wi-Fi"] }
        viewModel.addSSID()
        await waitUntil { viewModel.ssids == ["Home Wi-Fi", ""] }
        viewModel.removeSSID(at: 1)
        viewModel.removeSSIDs(at: IndexSet(integer: 0))
        #expect(viewModel.ssids.isEmpty)

        viewModel.addHardwareAddress()
        await waitUntil { viewModel.hardwareAddresses == ["aa:bb:cc:dd:ee:ff"] }
        viewModel.addHardwareAddress()
        await waitUntil { viewModel.hardwareAddresses.count == 2 }
        #expect(viewModel.hardwareAddresses.last == "")
        viewModel.removeHardwareAddress(at: 1)
        viewModel.removeHardwareAddresses(at: IndexSet(integer: 0))
        #expect(viewModel.hardwareAddresses.isEmpty)
    }

    /// Clearing a URL while the other one remains needs no check and saves straight away; with
    /// Home Assistant Cloud on, the cloud address is what gets checked.
    @Test func savesThatPassTheirCheckAreCommitted() async {
        let previousWebhooks = Current.webhooks
        Current.webhooks = PassingSendTestWebhookManager()
        defer { Current.webhooks = previousWebhooks }

        let server = makeServer(internalURL: "http://internal.example.com:8123")
        let clearing = ConnectionURLViewModel(server: server, urlType: .internal)
        clearing.url = ""
        var saved = 0
        clearing.save { saved += 1 }
        await waitUntil { saved == 1 }
        #expect(server.info.connection.address(for: .internal) == nil)

        server.update {
            $0.connection.set(address: URL(string: "https://example.ui.nabu.casa"), for: .remoteUI)
        }
        let cloud = ConnectionURLViewModel(server: server, urlType: .external)
        cloud.useCloud = true
        cloud.save { saved += 1 }
        await waitUntil { saved == 2 }
        #expect(server.info.connection.useCloud)
    }

    /// Removing the only URL left is refused outright, with no way to save anyway.
    @Test func removingTheLastURLIsRefused() async {
        let server = makeServer(internalURL: nil)
        server.update { $0.connection.set(address: nil, for: .external) }
        let viewModel = ConnectionURLViewModel(server: server, urlType: .internal)
        viewModel.url = ""
        viewModel.useCloud = false
        viewModel.save {}
        await waitUntil { viewModel.showError }
        #expect(viewModel.showError)
        #expect(!viewModel.canCommitAnyway)
        #expect(viewModel.errorMessage == L10n.Settings.ConnectionSection.Errors.cannotRemoveLastUrl)
    }

    private func waitUntil(_ condition: () -> Bool) async {
        for _ in 0 ..< 1000 where !condition() {
            try? await Task.sleep(nanoseconds: 10_000_000)
        }
    }
}

/// Answers every URL check at once.
private final class PassingSendTestWebhookManager: WebhookManager {
    override func sendTest(server: Server, baseURL: URL) -> Promise<Void> {
        .value(())
    }
}
