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

    func perform(point: OnboardingAuthStepPoint) -> Promise<Void> {
        let connection = api.server.info.connection
        let urls = Self.uncheckedURLs(of: connection)
        guard connection.clientCertificate == nil, !urls.isEmpty else {
            return .value(())
        }

        return firstly {
            when(fulfilled: urls.map(OnboardingAuthStepClientCertificate.requiresClientCertificate(at:)))
        }.then { [presenter] results -> Promise<ClientCertificate?> in
            let requiresClientCertificate = results.contains(true)
            Current.Log.info("[mTLS] Server URLs require a client certificate: \(requiresClientCertificate)")
            guard requiresClientCertificate else { return .value(nil) }
            return OnboardingAuthStepClientCertificate.promptForCertificate(presenter: presenter).map { $0 }
        }.done { [api] certificate in
            guard let certificate else { return }
            api.server.update { $0.connection.clientCertificate = certificate }
        }
    }
}
