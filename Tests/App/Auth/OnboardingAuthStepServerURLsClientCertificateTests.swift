@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
@MainActor
struct OnboardingAuthStepServerURLsClientCertificateTests {
    private static let signedInURL = URL(string: "http://homeassistant.local:8123")!
    private static let otherURL = URL(string: "https://example.duckdns.org")!
    private static let linkURL = URL(string: "https://abcdef.ui.nabu.casa")!

    private func result(_ promise: Promise<Void>) async -> Swift.Result<Void, Error> {
        await withCheckedContinuation { continuation in
            promise.pipe { result in
                switch result {
                case .fulfilled:
                    continuation.resume(returning: .success(()))
                case let .rejected(error):
                    continuation.resume(returning: .failure(error))
                }
            }
        }
    }

    private func withServer(
        responding response: String,
        _ body: (URL) async throws -> Void
    ) async throws {
        let server = try CannedHTTPResponseServer(response: response)
        defer { server.stop() }
        let portValue = await server.waitForPort()
        let port = try #require(portValue)
        try await body(#require(URL(string: "http://127.0.0.1:\(port)")))
    }

    private func connection(
        internalURL: URL? = nil,
        externalURL: URL? = nil,
        remoteUIURL: URL? = nil,
        useCloud: Bool = true,
        clientCertificate: ClientCertificate? = nil
    ) -> ConnectionInfo {
        var info = ServerInfo.fake()
        info.connection.set(address: internalURL, for: .internal)
        info.connection.set(address: externalURL, for: .external)
        info.connection.set(address: remoteUIURL, for: .remoteUI)
        info.connection.useCloud = useCloud
        info.connection.clientCertificate = clientCertificate
        return info.connection
    }

    private func api(_ connection: ConnectionInfo) -> HomeAssistantAPI {
        HomeAssistantAPI(server: .fake(update: { $0.connection = connection }))
    }

    @Test func runsOnceRegistrationHasHandedBackTheServersURLs() {
        #expect(OnboardingAuthStepServerURLsClientCertificate.supportedPoints == [.afterRegister])
        let post = OnboardingAuth().postSteps.map(ObjectIdentifier.init)
        let index = post.firstIndex(of: ObjectIdentifier(OnboardingAuthStepServerURLsClientCertificate.self))
        let models = post.firstIndex(of: ObjectIdentifier(OnboardingAuthStepModels.self))
        let sensors = post.firstIndex(of: ObjectIdentifier(OnboardingAuthStepSensors.self))
        #expect(index != nil)
        if let index, let models, let sensors {
            #expect(index < models)
            #expect(index < sensors)
        }
    }

    @Test func checksEveryURLExceptTheOneOnboardingSignedInThrough() {
        let signedInInternally = connection(
            internalURL: Self.signedInURL,
            externalURL: Self.otherURL,
            remoteUIURL: Self.linkURL
        )
        #expect(OnboardingAuthStepServerURLsClientCertificate.uncheckedURLs(of: signedInInternally) == [
            Self.otherURL,
            Self.linkURL,
        ])

        let signedInExternally = connection(externalURL: Self.signedInURL, remoteUIURL: Self.linkURL)
        #expect(OnboardingAuthStepServerURLsClientCertificate.uncheckedURLs(of: signedInExternally) == [
            Self.linkURL,
        ])
    }

    @Test func leavesHomeAssistantLinkOutWhenTheServerDoesNotUseIt() {
        let withoutCloud = connection(
            internalURL: Self.signedInURL,
            externalURL: Self.otherURL,
            remoteUIURL: Self.linkURL,
            useCloud: false
        )
        #expect(OnboardingAuthStepServerURLsClientCertificate.uncheckedURLs(of: withoutCloud) == [Self.otherURL])
    }

    @Test func checksAnAddressSharedByTwoURLsOnce() throws {
        let sameAsExternal = try #require(URL(string: "https://example.duckdns.org/"))
        let shared = connection(
            internalURL: Self.signedInURL,
            externalURL: Self.otherURL,
            remoteUIURL: sameAsExternal
        )
        #expect(OnboardingAuthStepServerURLsClientCertificate.uncheckedURLs(of: shared) == [Self.otherURL])
    }

    @Test func promptsAsSoonAsOneURLAsksForACertificate() async throws {
        let slow = try #require(URL(string: "https://slow.example"))
        let pending = Promise<Bool>.pending()
        defer { pending.resolver.fulfill(false) }

        let requires = await OnboardingAuthStepServerURLsClientCertificate.anyRequiresClientCertificate(
            [slow, Self.linkURL],
            probe: { $0 == slow ? pending.promise : .value(true) }
        )
        #expect(requires)
    }

    @Test func needsNoCertificateOnlyOnceEveryURLHasAnswered() async {
        let requires = await OnboardingAuthStepServerURLsClientCertificate.anyRequiresClientCertificate(
            [Self.otherURL, Self.linkURL],
            probe: { _ in .value(false) }
        )
        #expect(!requires)
    }

    @Test(arguments: [false, true])
    func aURLAskingForACertificatePromptsForOne(viaHomeAssistantLink: Bool) async throws {
        Current.isCatalyst = false
        try await withServer(responding: CannedHTTPResponseServer.clientCertificateRequiredResponse) { url in
            let api = api(connection(
                internalURL: Self.signedInURL,
                externalURL: viaHomeAssistantLink ? nil : url,
                remoteUIURL: viaHomeAssistantLink ? url : nil
            ))
            let presenter = OnboardingAuthPresenter()
            let step = OnboardingAuthStepServerURLsClientCertificate(api: api, presenter: presenter)

            let promise = step.perform(point: .afterRegister)
            let prompted = await LoadTolerantDeadline.waitUntil { presenter.clientCertificateRequest != nil }
            #expect(prompted)
            let request = try #require(presenter.clientCertificateRequest)

            request.complete(with: ClientCertificate(keychainIdentifier: "test-identity", displayName: "Test"))
            let outcome = await result(promise)
            #expect((try? outcome.get()) != nil)
            #expect(api.server.info.connection.clientCertificate?.keychainIdentifier == "test-identity")
            #expect(presenter.clientCertificateRequest == nil)
        }
    }

    @Test func cancellingThePromptFailsOnboarding() async throws {
        Current.isCatalyst = false
        try await withServer(responding: CannedHTTPResponseServer.clientCertificateRequiredResponse) { url in
            let api = api(connection(externalURL: Self.signedInURL, remoteUIURL: url))
            let presenter = OnboardingAuthPresenter()
            let step = OnboardingAuthStepServerURLsClientCertificate(api: api, presenter: presenter)

            let promise = step.perform(point: .afterRegister)
            let prompted = await LoadTolerantDeadline.waitUntil { presenter.clientCertificateRequest != nil }
            #expect(prompted)
            try #require(presenter.clientCertificateRequest).cancel()

            guard case let .failure(error) = await result(promise) else {
                Issue.record("cancelling the prompt should fail onboarding")
                return
            }
            #expect((error as? OnboardingAuthError)?.kind == .clientCertificateRequired)
            #expect(api.server.info.connection.clientCertificate == nil)
            #expect(presenter.clientCertificateRequest == nil)
        }
    }

    @Test func urlsWithoutACertificateRequirementLetTheFlowContinue() async throws {
        let response = CannedHTTPResponseServer.httpResponse(status: "200 OK", body: "")
        try await withServer(responding: response) { url in
            let api = api(connection(internalURL: Self.signedInURL, externalURL: url))
            let presenter = OnboardingAuthPresenter()
            let step = OnboardingAuthStepServerURLsClientCertificate(api: api, presenter: presenter)

            let outcome = await result(step.perform(point: .afterRegister))
            #expect((try? outcome.get()) != nil)
            #expect(presenter.clientCertificateRequest == nil)
            #expect(api.server.info.connection.clientCertificate == nil)
        }
    }

    @Test(arguments: [false, true])
    func skipsTheCheckWhenNothingIsLeftToCheck(hasCertificate: Bool) async throws {
        try await withServer(responding: CannedHTTPResponseServer.clientCertificateRequiredResponse) { url in
            let existing = ClientCertificate(keychainIdentifier: "existing-identity", displayName: "Existing")
            let api = api(
                hasCertificate
                    ? connection(externalURL: Self.signedInURL, remoteUIURL: url, clientCertificate: existing)
                    : connection(externalURL: url)
            )
            let presenter = OnboardingAuthPresenter()
            let step = OnboardingAuthStepServerURLsClientCertificate(api: api, presenter: presenter)

            let outcome = await result(step.perform(point: .afterRegister))
            #expect((try? outcome.get()) != nil)
            #expect(presenter.clientCertificateRequest == nil)
            #expect(api.server.info.connection.clientCertificate == (hasCertificate ? existing : nil))
        }
    }
}
