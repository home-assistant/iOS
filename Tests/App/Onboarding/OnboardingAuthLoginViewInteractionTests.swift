@testable import HomeAssistant
import PromiseKit
@testable import Shared
import SwiftUI
import Testing
import UIKit
import WebKit

/// The login page as re-authentication presents it: in its own navigation bar with a banner on
/// top, a reload button and a Cancel that ends the login. The page points at a loopback port
/// nothing listens on.
@MainActor
struct OnboardingAuthLoginViewInteractionTests {
    private func show(_ viewModel: OnboardingAuthLoginViewModel) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(
            OnboardingAuthLoginView(viewModel: viewModel, style: .modal, banner: "Sign in again to continue"),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
    }

    @Test func showsTheBannerAndCancels() async throws {
        let viewModel = try OnboardingAuthLoginViewModel(
            authDetails: OnboardingAuthDetails(baseURL: #require(URL(string: "http://127.0.0.1:9")))
        )
        let driver = await show(viewModel)
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains("Sign in again to continue"))

        await #expect(driver.tapBarButton(titled: L10n.cancelLabel))
        #expect(viewModel.promise.isRejected)
    }

    @Test func reloadLoadsTheLoginPageAgain() async throws {
        let viewModel = try OnboardingAuthLoginViewModel(
            authDetails: OnboardingAuthDetails(baseURL: #require(URL(string: "http://127.0.0.1:9")))
        )
        let driver = await show(viewModel)
        defer { driver.close() }

        viewModel.webView.stopLoading()
        viewModel.webView.loadHTMLString("<p>elsewhere</p>", baseURL: nil)
        #expect(viewModel.webView.url != viewModel.authDetails.url)

        let reload = try #require(driver.barButtons.first { $0.title != L10n.cancelLabel })
        let index = try #require(driver.barButtons.firstIndex { $0 === reload })
        await driver.tapBarButton(index)

        await #expect(driver.waitUntil { viewModel.webView.url == viewModel.authDetails.url })
        viewModel.cancel()
    }
}
