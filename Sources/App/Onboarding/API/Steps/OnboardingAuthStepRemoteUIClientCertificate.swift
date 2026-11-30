import Foundation
import PromiseKit
import Shared

struct OnboardingAuthStepRemoteUIClientCertificate: OnboardingAuthPostStep {
    var api: HomeAssistantAPI
    var presenter: OnboardingAuthPresenter

    static var supportedPoints: Set<OnboardingAuthStepPoint> {
        Set([.afterRegister])
    }

    func perform(point: OnboardingAuthStepPoint) -> Promise<Void> {
        let connection = api.server.info.connection
        guard connection.clientCertificate == nil, connection.useCloud,
              let remoteUIURL = connection.address(for: .remoteUI) else {
            return .value(())
        }

        return firstly {
            OnboardingAuthStepClientCertificate.requiresClientCertificate(at: remoteUIURL)
        }.then { [presenter] requiresClientCertificate -> Promise<ClientCertificate?> in
            Current.Log.info("[mTLS] Remote UI requires a client certificate: \(requiresClientCertificate)")
            guard requiresClientCertificate else { return .value(nil) }
            return OnboardingAuthStepClientCertificate.promptForCertificate(presenter: presenter).map { $0 }
        }.done { [api] certificate in
            guard let certificate else { return }
            api.server.update { $0.connection.clientCertificate = certificate }
        }
    }
}
