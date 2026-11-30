import Foundation
import PromiseKit
import Shared

struct OnboardingAuthStepServerURLsClientCertificate: OnboardingAuthPostStep {
    var api: HomeAssistantAPI
    var presenter: OnboardingAuthPresenter

    static var supportedPoints: Set<OnboardingAuthStepPoint> {
        Set([.afterRegister])
    }

    static func uncheckedURLs(of connection: ConnectionInfo) -> [URL] {
        var checked = URL.hostAndPortIdentities(of: [OnboardingAuthStepConfig.signedInURL(of: connection)])
        let types: [ConnectionInfo.URLType] = connection.useCloud
            ? [.internal, .external, .remoteUI]
            : [.internal, .external]
        return types.compactMap { connection.address(for: $0) }.filter { url in
            guard let identity = url.hostAndPortIdentity else { return false }
            return checked.insert(identity).inserted
        }
    }

    static func anyRequiresClientCertificate(
        _ urls: [URL],
        probe: @escaping (URL) -> Promise<Bool> = OnboardingAuthStepClientCertificate.requiresClientCertificate(at:)
    ) async -> Bool {
        let results = AsyncStream<Bool> { continuation in
            for url in urls {
                probe(url).done { continuation.yield($0) }.cauterize()
            }
        }
        return await results.prefix(urls.count).contains(true)
    }

    func perform(point: OnboardingAuthStepPoint) -> Promise<Void> {
        let connection = api.server.info.connection
        let urls = Self.uncheckedURLs(of: connection)
        guard connection.clientCertificate == nil, !urls.isEmpty else {
            return .value(())
        }

        return Promise { seal in
            Task { @MainActor in
                do {
                    try await requestCertificateIfRequired(at: urls)
                    seal.fulfill(())
                } catch {
                    seal.reject(error)
                }
            }
        }
    }

    @MainActor
    private func requestCertificateIfRequired(at urls: [URL]) async throws {
        let requiresClientCertificate = await Self.anyRequiresClientCertificate(urls)
        Current.Log.info("[mTLS] Server URLs require a client certificate: \(requiresClientCertificate)")
        guard requiresClientCertificate else { return }

        let certificate = try await OnboardingAuthStepClientCertificate.promptForCertificate(presenter: presenter)
            .asyncValue()
        api.server.update { $0.connection.clientCertificate = certificate }
    }
}
