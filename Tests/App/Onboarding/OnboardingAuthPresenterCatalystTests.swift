@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// On Mac Catalyst the client certificate import is a page of the onboarding path rather than a
/// sheet, and dismissing it pops that page.
@Suite(.isolatedEnvironment { $0.isCatalyst = true })
@MainActor
struct OnboardingAuthPresenterCatalystTests {
    @Test func theCertificateImportIsPushedAndPoppedAsAPage() {
        let presenter = OnboardingAuthPresenter()
        let request = OnboardingClientCertificateRequest(onImport: { _ in }, onCancel: {})
        presenter.push(.serversList)

        presenter.present(clientCertificateRequest: request)

        #expect(presenter.path == [.serversList, .clientCertificate(request)])
        #expect(presenter.clientCertificateRequest == nil)

        presenter.dismissClientCertificateRequest()

        #expect(presenter.path == [.serversList])
    }
}
