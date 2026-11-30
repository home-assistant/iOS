@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
@MainActor
struct OnboardingAuthStepRemoteUIClientCertificateTests {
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

    private func withHomeAssistantLink(
        responding response: String,
        _ body: (URL) async throws -> Void
    ) async throws {
        let server = try CannedHTTPResponseServer(response: response)
        defer { server.stop() }
        let portValue = await server.waitForPort()
        let port = try #require(portValue)
        try await body(#require(URL(string: "http://127.0.0.1:\(port)")))
    }

    private func api(
        remoteUIURL: URL?,
        useCloud: Bool = true,
        clientCertificate: ClientCertificate? = nil
    ) -> HomeAssistantAPI {
        HomeAssistantAPI(server: .fake(update: {
            $0.connection.set(address: remoteUIURL, for: .remoteUI)
            $0.connection.useCloud = useCloud
            $0.connection.clientCertificate = clientCertificate
        }))
    }

    @Test func runsOnceRegistrationHasHandedBackTheHomeAssistantLinkURL() {
        #expect(OnboardingAuthStepRemoteUIClientCertificate.supportedPoints == [.afterRegister])
        let post = OnboardingAuth().postSteps.map(ObjectIdentifier.init)
        let index = post.firstIndex(of: ObjectIdentifier(OnboardingAuthStepRemoteUIClientCertificate.self))
        let register = post.firstIndex(of: ObjectIdentifier(OnboardingAuthStepRegister.self))
        let models = post.firstIndex(of: ObjectIdentifier(OnboardingAuthStepModels.self))
        let sensors = post.firstIndex(of: ObjectIdentifier(OnboardingAuthStepSensors.self))
        #expect(index != nil)
        #expect(register != nil)
        if let index, let models, let sensors {
            #expect(index < models)
            #expect(index < sensors)
        }
    }

    @Test(arguments: [true, false])
    func homeAssistantLinkAskingForACertificatePromptsForOne(imports: Bool) async throws {
        try await withHomeAssistantLink(responding: CannedHTTPResponseServer.clientCertificateRequiredResponse) { url in
            let api = api(remoteUIURL: url)
            let presenter = OnboardingAuthPresenter()
            let step = OnboardingAuthStepRemoteUIClientCertificate(api: api, presenter: presenter)

            let promise = step.perform(point: .afterRegister)
            let prompted = await LoadTolerantDeadline.waitUntil { presenter.clientCertificateRequest != nil }
            #expect(prompted)
            let request = try #require(presenter.clientCertificateRequest)

            if imports {
                request.complete(with: ClientCertificate(keychainIdentifier: "test-identity", displayName: "Test"))
                let outcome = await result(promise)
                #expect((try? outcome.get()) != nil)
                #expect(api.server.info.connection.clientCertificate?.keychainIdentifier == "test-identity")
            } else {
                request.cancel()
                let outcome = await result(promise)
                guard case let .failure(error) = outcome else {
                    Issue.record("cancelling the prompt should fail onboarding")
                    return
                }
                #expect((error as? OnboardingAuthError)?.kind == .clientCertificateRequired)
                #expect(api.server.info.connection.clientCertificate == nil)
            }
            #expect(presenter.clientCertificateRequest == nil)
        }
    }

    @Test func homeAssistantLinkWithoutACertificateRequirementLetsTheFlowContinue() async throws {
        let response = CannedHTTPResponseServer.httpResponse(status: "200 OK", body: "")
        try await withHomeAssistantLink(responding: response) { url in
            let api = api(remoteUIURL: url)
            let presenter = OnboardingAuthPresenter()
            let step = OnboardingAuthStepRemoteUIClientCertificate(api: api, presenter: presenter)

            let outcome = await result(step.perform(point: .afterRegister))
            #expect((try? outcome.get()) != nil)
            #expect(presenter.clientCertificateRequest == nil)
            #expect(api.server.info.connection.clientCertificate == nil)
        }
    }

    @Test(arguments: [
        (hasRemoteUIURL: false, useCloud: true, hasCertificate: false),
        (hasRemoteUIURL: true, useCloud: false, hasCertificate: false),
        (hasRemoteUIURL: true, useCloud: true, hasCertificate: true),
    ])
    func skipsTheCheckWhenHomeAssistantLinkIsNotUsedOrACertificateIsAlreadySet(
        hasRemoteUIURL: Bool,
        useCloud: Bool,
        hasCertificate: Bool
    ) async throws {
        try await withHomeAssistantLink(responding: CannedHTTPResponseServer.clientCertificateRequiredResponse) { url in
            let existing = ClientCertificate(keychainIdentifier: "existing-identity", displayName: "Existing")
            let api = api(
                remoteUIURL: hasRemoteUIURL ? url : nil,
                useCloud: useCloud,
                clientCertificate: hasCertificate ? existing : nil
            )
            let presenter = OnboardingAuthPresenter()
            let step = OnboardingAuthStepRemoteUIClientCertificate(api: api, presenter: presenter)

            let outcome = await result(step.perform(point: .afterRegister))
            #expect((try? outcome.get()) != nil)
            #expect(presenter.clientCertificateRequest == nil)
            #expect(api.server.info.connection.clientCertificate == (hasCertificate ? existing : nil))
        }
    }
}
