import HAKit
@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

/// The onboarding connection error screen: the description, error code and server response it
/// lists for each kind of failure, and the troubleshooting anchor it links to.
@MainActor
struct OnboardingErrorViewTests {
    private func render(_ error: Error) {
        let controller = UIHostingController(rootView: OnboardingErrorView(error: error))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 1200))
        window.rootViewController = controller
        window.isHidden = false
        controller.view.setNeedsLayout()
        controller.view.layoutIfNeeded()
        window.isHidden = true
        window.rootViewController = nil
    }

    @Test func rendersAPlainError() {
        render(HAError.internal(debugDescription: "Something broke"))
        render(URLError(.timedOut))
    }

    @Test func rendersAnOnboardingErrorWithItsCodeAndResponse() {
        render(OnboardingAuthError(
            kind: .other(URLError(.cannotFindHost)),
            data: Data("<html>Bad gateway</html>".utf8)
        ))
        render(OnboardingAuthError(kind: .invalidURL))
        render(OnboardingAuthError(kind: .basicAuth))
        render(OnboardingAuthError(kind: .authenticationUnsupported("digest")))
        render(OnboardingAuthError(kind: .sslUntrusted([URLError(.serverCertificateUntrusted)])))
        render(OnboardingAuthError(kind: .clientCertificateRequired))
    }

    private final class OpenedURLs {
        var urls: [URL] = []
    }

    private func moreInfoURL(for error: Error) async -> URL? {
        let opened = OpenedURLs()
        let driver = await SwiftUIScreenDriver.show(
            OnboardingErrorView(error: error)
                .environment(\.openURL, OpenURLAction { url in
                    opened.urls.append(url)
                    return .handled
                }),
            size: CGSize(width: 390, height: 1200),
            inNavigationStack: false
        )
        defer { driver.close() }
        await #expect(driver.tapButton(titled: L10n.Onboarding.ConnectionError.moreInfoButton))
        return opened.urls.last
    }

    @Test func moreInfoOpensTheTroubleshootingSectionForTheError() async throws {
        let docs = AppConstants.WebURLs.companionAppDocsTroubleshooting.absoluteString

        await #expect(moreInfoURL(for: OnboardingAuthError(kind: .basicAuth))?.absoluteString == docs + "#basic_auth")
        await #expect(moreInfoURL(for: URLError(.timedOut))?.absoluteString == docs)
    }
}
