@testable import HomeAssistant
import Shared
import WebKit
import XCTest

final class WebViewScriptMessageHandlerTests: XCTestCase {
    private var sut: WebViewScriptMessageHandler!
    private var mockWebViewController: MockWebViewController!
    private var mockExternalMessageHandler: MockWebViewExternalMessageHandler!
    private var originalServers: ServerManager!
    private var originalCachedApis: [Identifier<Server>: HomeAssistantAPI]!

    override func setUp() async throws {
        mockWebViewController = MockWebViewController()
        mockExternalMessageHandler = MockWebViewExternalMessageHandler()
        mockWebViewController.webViewExternalMessageHandler = mockExternalMessageHandler
        sut = WebViewScriptMessageHandler()
        sut.webView = mockWebViewController
        originalServers = Current.servers
        originalCachedApis = Current.cachedApis
    }

    override func tearDown() async throws {
        sut = nil
        mockWebViewController = nil
        mockExternalMessageHandler = nil
        Current.servers = originalServers
        Current.cachedApis = originalCachedApis
    }

    @MainActor func testGetExternalAuthInBackgroundIsNotRejected() {
        sut.isAppInBackground = { true }

        sut.handle(messageName: "getExternalAuth", messageBody: ["callback": "window.externalAuthSetToken"])
        sut.deliverDeferredMessages()

        XCTAssertFalse(mockWebViewController.evaluateJavaScriptCalled)
    }

    @MainActor func testGetExternalAuthInBackgroundIsAnsweredWithATokenOnceTheAppIsActive() throws {
        _ = givenLoggedInServer()
        sut.isAppInBackground = { true }
        sut.handle(messageName: "getExternalAuth", messageBody: ["callback": "window.externalAuthSetToken"])

        let answered = expectation(description: "getExternalAuth callback ran")
        mockWebViewController.evaluateJavaScriptExpectation = answered
        sut.isAppInBackground = { false }
        sut.deliverDeferredMessages()

        wait(for: [answered], timeout: 10)
        XCTAssertEqual(mockWebViewController.evaluateJavaScriptCallCount, 1)
        let script = try XCTUnwrap(mockWebViewController.lastEvaluatedJavaScriptScript)
        XCTAssertTrue(script.hasPrefix("window.externalAuthSetToken(true, "))
        XCTAssertTrue(script.contains("FakeAccessToken"))
    }

    @MainActor func testGetExternalAuthHeldInBackgroundKeepsAForcedRefresh() {
        _ = givenLoggedInServer()
        sut.isAppInBackground = { true }
        sut.handle(
            messageName: "getExternalAuth",
            messageBody: ["callback": "window.externalAuthSetToken", "force": true]
        )
        sut.handle(messageName: "getExternalAuth", messageBody: ["callback": "window.externalAuthSetToken"])

        let failed = expectation(description: "forced refresh failed")
        mockWebViewController.handleExternalAuthFailureExpectation = failed
        sut.isAppInBackground = { false }
        sut.deliverDeferredMessages()

        wait(for: [failed], timeout: 10)
        XCTAssertEqual(
            mockWebViewController.lastEvaluatedJavaScriptScript,
            "window.externalAuthSetToken(false, 'Token unavailable')"
        )
    }

    @MainActor func testGetExternalAuthInBackgroundIsAnsweredOnlyOnce() {
        _ = givenLoggedInServer()
        sut.isAppInBackground = { true }
        sut.handle(messageName: "getExternalAuth", messageBody: ["callback": "window.externalAuthSetToken"])

        let answered = expectation(description: "getExternalAuth callback ran")
        mockWebViewController.evaluateJavaScriptExpectation = answered
        sut.isAppInBackground = { false }
        sut.deliverDeferredMessages()
        sut.deliverDeferredMessages()

        wait(for: [answered], timeout: 10)
        XCTAssertEqual(mockWebViewController.evaluateJavaScriptCallCount, 1)
    }

    @MainActor func testGetExternalAuthInBackgroundWithoutCallbackDoesNothing() {
        sut.isAppInBackground = { true }

        sut.handle(messageName: "getExternalAuth", messageBody: ["force": false])
        sut.isAppInBackground = { false }
        sut.deliverDeferredMessages()

        XCTAssertFalse(mockWebViewController.evaluateJavaScriptCalled)
    }

    @MainActor func testGetExternalAuthInBackgroundWithNonStringCallbackDoesNothing() {
        sut.isAppInBackground = { true }

        sut.handle(messageName: "getExternalAuth", messageBody: ["callback": 123])
        sut.isAppInBackground = { false }
        sut.deliverDeferredMessages()

        XCTAssertFalse(mockWebViewController.evaluateJavaScriptCalled)
    }

    @MainActor func testExternalBusInBackgroundIsIgnored() {
        sut.isAppInBackground = { true }

        sut.handle(messageName: "externalBus", messageBody: ["id": 1])

        XCTAssertFalse(mockExternalMessageHandler.handleExternalMessageCalled)
        XCTAssertFalse(mockWebViewController.evaluateJavaScriptCalled)
    }

    @MainActor func testExternalBusInForegroundIsHandled() {
        sut.isAppInBackground = { false }

        sut.handle(messageName: "externalBus", messageBody: ["id": 1])

        XCTAssertTrue(mockExternalMessageHandler.handleExternalMessageCalled)
        XCTAssertEqual(mockExternalMessageHandler.handleExternalMessageParams?["id"] as? Int, 1)
    }

    /// The frontend waits for its `config/get` reply before it asks for a token, so a page that loaded in the
    /// background would never connect if the request were dropped.
    @MainActor func testConfigGetInBackgroundIsDeliveredOnceTheAppIsActive() {
        sut.isAppInBackground = { true }
        sut.handle(messageName: "externalBus", messageBody: ["id": 1, "type": "config/get"])
        XCTAssertFalse(mockExternalMessageHandler.handleExternalMessageCalled)

        sut.isAppInBackground = { false }
        sut.deliverDeferredMessages()

        XCTAssertEqual(handledExternalMessageTypes, ["config/get"])
    }

    /// An older page is gone by the time the app is back, and an older connection report is stale.
    @MainActor func testOnlyTheLatestOfEachMessageHeldInBackgroundIsDelivered() {
        sut.isAppInBackground = { true }
        sut.handle(messageName: "externalBus", messageBody: ["type": "connection-status", "payload": ["event": "a"]])
        sut.handle(messageName: "externalBus", messageBody: ["type": "frontend/loaded"])
        sut.handle(messageName: "externalBus", messageBody: ["type": "connection-status", "payload": ["event": "b"]])

        sut.isAppInBackground = { false }
        sut.deliverDeferredMessages()

        XCTAssertEqual(handledExternalMessageTypes, ["frontend/loaded", "connection-status"])
        let events = mockExternalMessageHandler.handledExternalMessages.map {
            ($0["payload"] as? [String: String])?["event"]
        }
        XCTAssertEqual(events, [nil, "b"])
    }

    @MainActor func testMessagesHeldInBackgroundAreHandledBeforeTheNextOne() {
        sut.isAppInBackground = { true }
        sut.handle(messageName: "externalBus", messageBody: ["id": 1, "type": "config/get"])

        sut.isAppInBackground = { false }
        sut.handle(messageName: "externalBus", messageBody: ["id": 2, "type": "haptic"])

        XCTAssertEqual(mockExternalMessageHandler.handledExternalMessages.map { $0["id"] as? Int }, [1, 2])
    }

    @MainActor func testMessagesHeldInBackgroundWaitWhileTheAppIsStillInBackground() {
        sut.isAppInBackground = { true }
        sut.handle(messageName: "externalBus", messageBody: ["id": 1, "type": "config/get"])

        sut.deliverDeferredMessages()

        XCTAssertFalse(mockExternalMessageHandler.handleExternalMessageCalled)
    }

    @MainActor func testMessagesHeldInBackgroundAreDeliveredOnlyOnce() {
        sut.isAppInBackground = { true }
        sut.handle(messageName: "externalBus", messageBody: ["id": 1, "type": "config/get"])

        sut.isAppInBackground = { false }
        sut.deliverDeferredMessages()
        sut.deliverDeferredMessages()

        XCTAssertEqual(handledExternalMessageTypes, ["config/get"])
    }

    @MainActor func testOtherExternalBusMessagesInBackgroundAreStillIgnored() {
        sut.isAppInBackground = { true }
        sut.handle(messageName: "externalBus", messageBody: ["id": 1, "type": "haptic"])

        sut.isAppInBackground = { false }
        sut.deliverDeferredMessages()

        XCTAssertFalse(mockExternalMessageHandler.handleExternalMessageCalled)
    }

    @MainActor func testFrontendRestoredIsForwardedToTheController() {
        sut.isAppInBackground = { false }

        sut.handle(messageName: "frontendRestored", messageBody: ["type": "frontend/restored"])

        XCTAssertTrue(mockWebViewController.handleFrontendRestoredFromPageCacheCalled)
    }

    /// Logging out only invalidates the credentials: the server has to stay registered so everything
    /// configured against it survives, with the user asked to log in again.
    @MainActor func testRevokeExternalAuthKeepsServerAndAsksToLogInAgain() {
        let server = givenLoggedInServer()

        let calledBack = expectation(description: "sign out callback ran")
        mockWebViewController.evaluateJavaScriptExpectation = calledBack
        sut.isAppInBackground = { false }

        sut.handle(messageName: "revokeExternalAuth", messageBody: ["callback": "window.externalBusRevoke"])

        wait(for: [calledBack], timeout: 10)
        XCTAssertEqual(mockWebViewController.lastEvaluatedJavaScriptScript, "window.externalBusRevoke(true)")
        mockWebViewController.lastEvaluatedJavaScriptCompletion?(nil, nil)

        XCTAssertEqual(Current.servers.all.map(\.identifier), [server.identifier])
        XCTAssertNotNil(Current.api(for: server))
        XCTAssertTrue(mockWebViewController.showLoggedOutStateCalled)
    }

    @MainActor func testThemeVariablesAreStoredForTheServerAndAppearanceTheWebViewReports() {
        let previousProvider = Current.frontendTheme
        defer { Current.frontendTheme = previousProvider }
        let provider = SpyFrontendThemeProvider()
        Current.frontendTheme = { provider }
        mockWebViewController.server = ServerFixture.standard
        mockWebViewController.traitCollection = UITraitCollection(userInterfaceStyle: .light)
        let stored = expectation(description: "theme stored")
        provider.storeExpectation = stored
        sut.isAppInBackground = { false }

        sut.handle(messageName: "updateThemeVariables", messageBody: [
            "darkMode": true,
            "variables": [["name": "--primary-color", "value": "rgb(3, 169, 244)", "color": "rgb(3, 169, 244)"]],
        ])

        wait(for: [stored], timeout: 10)
        XCTAssertEqual(provider.storedServerId, ServerFixture.standard.identifier.rawValue)
        XCTAssertEqual(provider.storedAppearance, .dark)
        XCTAssertEqual(provider.storedVariables.map(\.name), ["--primary-color"])
    }

    @MainActor func testThemeVariablesInBackgroundAreIgnored() {
        let previousProvider = Current.frontendTheme
        defer { Current.frontendTheme = previousProvider }
        let provider = SpyFrontendThemeProvider()
        Current.frontendTheme = { provider }
        sut.isAppInBackground = { true }

        sut.handle(messageName: "updateThemeVariables", messageBody: [
            "variables": [["name": "--primary-color", "value": "rgb(0, 0, 0)"]],
        ])

        XCTAssertFalse(provider.storeCalled)
    }

    /// Nothing to attribute the capture to: the web view went away between the message being posted
    /// and it being handled.
    @MainActor func testThemeVariablesWithoutAWebViewAreDropped() {
        let previousProvider = Current.frontendTheme
        defer { Current.frontendTheme = previousProvider }
        let provider = SpyFrontendThemeProvider()
        Current.frontendTheme = { provider }
        sut.webView = nil
        sut.isAppInBackground = { false }

        sut.handle(messageName: "updateThemeVariables", messageBody: [
            "variables": [["name": "--primary-color", "value": "rgb(0, 0, 0)"]],
        ])

        XCTAssertFalse(provider.storeCalled)
    }

    /// An unusable payload must not replace a good theme with an empty one.
    @MainActor func testThemeVariablesWithNothingWorthStoringAreDropped() {
        let previousProvider = Current.frontendTheme
        defer { Current.frontendTheme = previousProvider }
        let provider = SpyFrontendThemeProvider()
        Current.frontendTheme = { provider }
        sut.isAppInBackground = { false }

        sut.handle(messageName: "updateThemeVariables", messageBody: ["variables": []])

        XCTAssertFalse(provider.storeCalled)
    }

    @MainActor func testScriptMessagesWithADictionaryBodyAreHandled() {
        sut.isAppInBackground = { false }

        sut.userContentController(
            WKUserContentController(),
            didReceive: StubScriptMessage(name: "externalBus", body: ["type": "config/get", "id": 1])
        )
        sut.userContentController(
            WKUserContentController(),
            didReceive: StubScriptMessage(name: "externalBus", body: "not a dictionary")
        )

        XCTAssertEqual(handledExternalMessageTypes, ["config/get"])
    }

    @MainActor func testThemeColorsAreCachedForTheAppearanceAndTheUIRestyled() {
        let traitCollection = UITraitCollection(userInterfaceStyle: .light)
        let key = ThemeColors.InterfaceStyle(traitCollection: traitCollection).userDefaultsKey
        let previous = prefs.object(forKey: key)
        defer { prefs.set(previous, forKey: key) }
        mockWebViewController.traitCollection = traitCollection
        sut.isAppInBackground = { false }

        sut.handle(messageName: "updateThemeColors", messageBody: ["--primary-color": " #123456 "])

        let cached = prefs.object(forKey: key) as? [String: String]
        XCTAssertEqual(cached?["--primary-color"], "#123456")
        XCTAssertEqual(mockWebViewController.styleUICallCount, 1)
    }

    @MainActor func testErrorsAndUnknownMessagesAreOnlyLogged() {
        sut.isAppInBackground = { false }

        sut.handle(messageName: "logError", messageBody: ["message": "line 1\nline 2"])
        sut.handle(messageName: "notAMessage", messageBody: [:])

        XCTAssertFalse(mockWebViewController.evaluateJavaScriptCalled)
        XCTAssertTrue(mockExternalMessageHandler.handledExternalMessages.isEmpty)
    }

    @MainActor func testAnAuthCallbackThatFailsToRunIsOnlyLogged() throws {
        _ = givenLoggedInServer()
        let answered = expectation(description: "getExternalAuth callback ran")
        mockWebViewController.evaluateJavaScriptExpectation = answered
        sut.isAppInBackground = { false }

        sut.handle(messageName: "getExternalAuth", messageBody: ["callback": "window.externalAuthSetToken"])
        wait(for: [answered], timeout: 10)
        let completion = try XCTUnwrap(mockWebViewController.lastEvaluatedJavaScriptCompletion)
        completion(nil, URLError(.cancelled))
        completion(true, nil)

        XCTAssertEqual(mockWebViewController.evaluateJavaScriptCallCount, 1)
        XCTAssertFalse(mockWebViewController.handleExternalAuthFailureCalled)
    }

    @MainActor func testARefusedAuthCallbackThatFailsToRunIsOnlyLogged() throws {
        _ = givenLoggedInServer()
        let failed = expectation(description: "forced refresh failed")
        mockWebViewController.handleExternalAuthFailureExpectation = failed
        sut.isAppInBackground = { false }

        sut.handle(
            messageName: "getExternalAuth",
            messageBody: ["callback": "window.externalAuthSetToken", "force": true]
        )
        wait(for: [failed], timeout: 10)
        let completion = try XCTUnwrap(mockWebViewController.lastEvaluatedJavaScriptCompletion)
        completion(nil, URLError(.cancelled))

        XCTAssertEqual(
            mockWebViewController.lastEvaluatedJavaScriptScript,
            "window.externalAuthSetToken(false, 'Token unavailable')"
        )
    }

    @MainActor func testASignOutCallbackThatFailsStillAsksToLogInAgain() {
        _ = givenLoggedInServer()
        let calledBack = expectation(description: "sign out callback ran")
        mockWebViewController.evaluateJavaScriptExpectation = calledBack
        sut.isAppInBackground = { false }

        sut.handle(messageName: "revokeExternalAuth", messageBody: ["callback": "window.externalBusRevoke"])
        wait(for: [calledBack], timeout: 10)
        mockWebViewController.lastEvaluatedJavaScriptCompletion?(nil, URLError(.cancelled))

        XCTAssertTrue(mockWebViewController.showLoggedOutStateCalled)
    }

    private var handledExternalMessageTypes: [String?] {
        mockExternalMessageHandler.handledExternalMessages.map { $0["type"] as? String }
    }

    /// Points the environment at a single server the mock web view is showing. Its only URL refuses
    /// connections immediately, so the revoke request fails fast instead of reaching the network.
    @MainActor private func givenLoggedInServer() -> Server {
        let servers = FakeServerManager(initial: 0)
        let server = servers.addFake()
        server.update { info in
            info.connection.set(address: URL(string: "http://127.0.0.1:1")!, for: ConnectionInfo.URLType.external)
        }
        Current.servers = servers
        Current.cachedApis = [server.identifier: HomeAssistantAPI(server: server)]
        mockWebViewController.server = server
        return server
    }
}
