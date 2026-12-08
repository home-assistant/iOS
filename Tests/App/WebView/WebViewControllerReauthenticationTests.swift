@testable import HomeAssistant
import OHHTTPStubs
import OHHTTPStubsSwift
@testable import Shared
import SwiftUI
import UIKit
import XCTest

@MainActor
final class WebViewControllerReauthenticationTests: XCTestCase {
    private var previousWebsiteDataStoreHandler: WebsiteDataStoreHandlerProtocol!
    private var window: UIWindow!
    private var previousCachedApis: [Identifier<Server>: HomeAssistantAPI]!

    override func setUp() {
        super.setUp()
        previousWebsiteDataStoreHandler = Current.websiteDataStoreHandler
        previousCachedApis = Current.cachedApis
        Current.websiteDataStoreHandler = MockWebsiteDataStoreHandler()
        window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
    }

    override func tearDown() {
        HTTPStubs.removeAllStubs()
        window.isHidden = true
        window.rootViewController = nil
        Current.websiteDataStoreHandler = previousWebsiteDataStoreHandler
        // The code under test caches an API for its server. XCTest keeps this test case alive for the
        // whole run, and an API left in the cache stays registered with the app's sensor container,
        // which every later sensor signal fans out to.
        Current.cachedApis = previousCachedApis
        previousCachedApis = nil
        super.tearDown()
    }

    private func makeSUT() -> WebViewController {
        let controller = WebViewController(server: .fake(identifier: "signed-in-again"))
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.loadViewIfNeeded()
        return controller
    }

    /// Skips the client certificate check, which would otherwise reach out to the server first.
    private let reauthenticator = with(ServerReauthenticator()) {
        $0.clientCertificateRequirement = { _ in .value(false) }
    }

    private func presentedLogin(of controller: WebViewController) async -> OnboardingAuthLoginViewModel? {
        await waitUntil { controller.presentedViewController is UIHostingController<OnboardingAuthLoginView> }
        return (controller.presentedViewController as? UIHostingController<OnboardingAuthLoginView>)?.rootView.viewModel
    }

    func testCancellingTheLoginTakesItDown() async throws {
        let sut = makeSUT()

        sut.performReauthentication(using: .external, reauthenticator: reauthenticator)
        let presented = await presentedLogin(of: sut)
        let login = try XCTUnwrap(presented)

        login.cancel()
        await waitUntil { sut.presentedViewController == nil }

        XCTAssertNil(sut.presentedViewController)
    }

    func testATokenTheServerRefusesIsShownAsAnError() async throws {
        stub(condition: isPath("/auth/token")) { _ in
            HTTPStubsResponse(jsonObject: ["error": "invalid_grant"], statusCode: 400, headers: nil)
        }
        let sut = makeSUT()

        sut.performReauthentication(using: .external, reauthenticator: reauthenticator)
        let presented = await presentedLogin(of: sut)
        let login = try XCTUnwrap(presented)
        let callback = try XCTUnwrap(URL(string: "homeassistant://auth-callback?code=abc"))
        login
            .webView(login.webView, decidePolicyFor: FakeWKNavigationAction(request: URLRequest(url: callback))) { _ in
            }

        await waitUntil { sut.presentedViewController is UIAlertController }

        XCTAssertEqual((sut.presentedViewController as? UIAlertController)?.title, L10n.Alerts.AuthRequired.title)
    }

    func testAnAddressTheServerDoesNotHaveIsShownAsAnError() async {
        let sut = makeSUT()

        sut.performReauthentication(using: .internal, reauthenticator: reauthenticator)
        await waitUntil { sut.presentedViewController is UIAlertController }

        XCTAssertTrue(sut.presentedViewController is UIAlertController)
    }

    /// Logging in again takes the login page down, leaves the logged-out state and reloads the frontend.
    func testASuccessfulLoginLeavesTheLoggedOutState() async throws {
        // A closed loopback port: neither the login page nor the reload reaches a real instance.
        let controller = WebViewController(server: .fake(identifier: "logged-in-again") {
            $0.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        })
        window.rootViewController = controller
        window.makeKeyAndVisible()
        controller.loadViewIfNeeded()
        controller.showLoggedOutState()
        XCTAssertTrue(controller.didLogOut)
        let reauthenticator = with(ServerReauthenticator()) {
            $0.clientCertificateRequirement = { _ in .value(false) }
            $0.fetchToken = { _, _, _, _ in
                .value(TokenInfo(accessToken: "new-access", refreshToken: "new-refresh", expiration: .distantFuture))
            }
        }

        controller.performReauthentication(using: .external, reauthenticator: reauthenticator)
        let presented = await presentedLogin(of: controller)
        let login = try XCTUnwrap(presented)
        let callback = try XCTUnwrap(URL(string: "homeassistant://auth-callback?code=abc"))
        login
            .webView(login.webView, decidePolicyFor: FakeWKNavigationAction(request: URLRequest(url: callback))) { _ in
            }
        await waitUntil(timeout: 30) { !controller.didLogOut && controller.presentedViewController == nil }

        XCTAssertFalse(controller.didLogOut)
        XCTAssertNil(controller.presentedViewController)
        XCTAssertEqual(controller.server.info.token.accessToken, "new-access")
    }

    private func waitUntil(timeout: TimeInterval = 5, _ condition: () -> Bool) async {
        let deadline = Date().addingTimeInterval(timeout)
        while !condition(), Date() < deadline {
            try? await Task.sleep(nanoseconds: 50_000_000)
        }
    }
}
