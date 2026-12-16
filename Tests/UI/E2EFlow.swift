import UserNotifications
import XCTest

/// The steps the end-to-end tests share, driven against a Home Assistant started from `.github/e2e`.
final class E2EFlow {
    enum Timeout {
        static let screen: TimeInterval = 30
        static let frontend: TimeInterval = 240
        static let optional: TimeInterval = 10
        static let loginReload: TimeInterval = 60
    }

    /// Overridable through the runner's environment: `xcodebuild` forwards any `TEST_RUNNER_`
    /// variable into the test process with the prefix stripped.
    enum Instance {
        static let url = value(for: "E2E_HOME_ASSISTANT_URL", default: "http://localhost:8123")
        static let secondURL = value(for: "E2E_HOME_ASSISTANT_SECOND_URL", default: "http://localhost:8124")
        static let username = value(for: "E2E_HOME_ASSISTANT_USERNAME", default: "citest")
        static let password = value(for: "E2E_HOME_ASSISTANT_PASSWORD", default: "h7jk99&U")
        static let clientCertificateFile = value(for: "E2E_CLIENT_CERTIFICATE_FILE", default: "")
        static let clientCertificatePassword = value(for: "E2E_CLIENT_CERTIFICATE_PASSWORD", default: "e2ep12pass")

        /// Onboarding only asks about local access and the home network when the server can be
        /// reached over plain HTTP; with an HTTPS URL it settles both on its own.
        static var usesHTTPS: Bool { url.lowercased().hasPrefix("https://") }

        private static func value(for key: String, default fallback: String) -> String {
            let value = ProcessInfo.processInfo.environment[key] ?? ""
            return value.isEmpty ? fallback : value
        }
    }

    let app: XCUIApplication
    private let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")

    var stepDelay: TimeInterval = 0

    init(app: XCUIApplication) {
        self.app = app
    }

    func pause() {
        guard stepDelay > 0 else { return }
        RunLoop.current.run(until: Date().addingTimeInterval(stepDelay))
    }

    func relaunch(asDevice vendorID: String) {
        app.terminate()
        app.launchArguments = Self.launchArguments + ["-E2E_VENDOR_IDENTIFIER", vendorID]
        app.launch()
    }

    /// Onboards with the release client ID rather than the debug one. Home Assistant allows the
    /// release iOS callback offline, but has to fetch `https://home-assistant.io/iOS/dev-auth` to
    /// allow the debug one, and it reads only the first 10 KB of that page, which no longer reaches
    /// the `redirect_uri` link tag. The debug pair is rejected with "Invalid redirect URI", so the
    /// flow could never log in.
    static let launchArguments = ["-FASTLANE_SNAPSHOT", "YES", "-AppleLanguages", "(en)", "-AppleLocale", "en_US"]

    /// Hands the flow's `client.p12` to onboarding in place of the file picker, which a UI test
    /// cannot drive: the picker runs in another process whose elements are not exposed.
    static var clientCertificateLaunchArguments: [String] {
        launchArguments + ["-E2E_CLIENT_CERTIFICATE_FILE", Instance.clientCertificateFile]
    }

    func onboard(importingClientCertificate: Bool = false) {
        waitForNotificationServer()
        tap(app.buttons[.onboardingWelcomeContinue], timeout: Timeout.screen, "welcome screen")
        logInThroughManualEntry(importingClientCertificate: importingClientCertificate)
        if !reachedDeviceNameScreen() {
            retryAfterConnectionError()
            logInThroughManualEntry(importingClientCertificate: importingClientCertificate)
            XCTAssertTrue(reachedDeviceNameScreen(), "Onboarding failed to connect twice in a row")
        }
        nameDevice()
        answerPermissions()
        grantNotificationPermission()
    }

    private func logInThroughManualEntry(importingClientCertificate: Bool) {
        connectThroughManualEntry()
        if importingClientCertificate {
            importClientCertificate()
        }
        logIn()
    }

    private func reachedDeviceNameScreen() -> Bool {
        let identifiers = [AccessibilityIdentifier.onboardingDeviceNameSave, .connectionErrorClose].map(\.rawValue)
        let outcome = app.buttons.matching(NSPredicate(format: "identifier IN %@", identifiers)).firstMatch
        let deadline = Date().addingTimeInterval(Timeout.frontend)
        while !outcome.exists, Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(2))
        }
        guard outcome.exists else {
            XCTFail("Timed out waiting for the device name screen")
            return true
        }
        return outcome.identifier != AccessibilityIdentifier.connectionErrorClose.rawValue
    }

    private func retryAfterConnectionError() {
        XCTContext.runActivity(named: "Onboarding stopped on a connection error; connecting again") { activity in
            let screenshot = XCTAttachment(screenshot: app.screenshot())
            screenshot.name = "Onboarding connection error"
            screenshot.lifetime = .keepAlways
            activity.add(screenshot)
            dismiss(app.buttons[.connectionErrorClose], "onboarding connection error")
        }
    }

    func addServer(at url: String) {
        tap(app.buttons[.settingsAddServer], timeout: Timeout.screen, "add server button")
        connectThroughManualEntry(to: url)
        logIn(in: webViewShowingLogin(timeout: Timeout.frontend))
        nameDevice()
        tapIfPresent(app.buttons[.onboardingLocalOnlyDisclaimerContinue], timeout: Timeout.screen)
        if tapIfPresent(app.buttons[.onboardingPrivacyLocationExactOption], timeout: Timeout.screen) {
            tap(app.buttons[.onboardingPrivacySensorsAllOption], timeout: Timeout.screen, "sensors option")
            tap(app.buttons[.onboardingPrivacyNext], timeout: Timeout.screen, "privacy next button")
        }
        tapIfPresent(app.buttons[.onboardingLocalAccessNext], timeout: Timeout.optional)
        tapIfPresent(app.buttons[.onboardingHomeNetworkNext], timeout: Timeout.optional)
        wait(for: app.descendants(matching: .any)[.settingsList], timeout: Timeout.frontend, "settings after adding")
        pause()
    }

    func setUpAsNewDevice(logins: Int = 1) {
        tap(
            app.buttons[.restoredRegistrationsNewDevice],
            timeout: Timeout.screen,
            "restored registrations screen"
        )
        for index in 0 ..< logins {
            if index > 0 {
                tap(app.buttons[.restoredRegistrationsNextContinue], timeout: Timeout.frontend, "next server screen")
            }
            logIn(in: webViewShowingLogin(timeout: Timeout.frontend))
        }
        // The login sheet stays up until every server is registered, and while it is up the screen behind
        // it is hidden from the accessibility tree: its button already counts as gone, and the login's own
        // web view passes for the frontend. Without this the flow moves on while registration is running.
        waitUntilGone(app.buttons[.loginRefresh], timeout: Timeout.frontend, "login sheet")
        waitUntilGone(
            app.buttons[.restoredRegistrationsNewDevice],
            timeout: Timeout.frontend,
            "restored registrations screen"
        )
        waitForFrontend("frontend after registering")
    }

    func replaceOldDevice() {
        tap(app.buttons[.restoredRegistrationsReplace], timeout: Timeout.screen, "restored registrations screen")
        tap(confirmationButton(labelContaining: "Replace"), timeout: Timeout.screen, "replace confirmation")
        waitUntilGone(
            app.buttons[.restoredRegistrationsReplace],
            timeout: Timeout.frontend,
            "restored registrations screen"
        )
        waitForFrontend("frontend after replacing")
    }

    func cancelSettingUpAsNewDevice() {
        tap(
            app.buttons[.restoredRegistrationsNewDevice],
            timeout: Timeout.screen,
            "restored registrations screen"
        )
        wait(for: webViewShowingLogin(timeout: Timeout.frontend), timeout: Timeout.frontend, "login sheet")
        tap(app.buttons[.loginCancel], timeout: Timeout.screen, "login cancel button")
        waitUntilGone(
            app.buttons[.restoredRegistrationsNewDevice],
            timeout: Timeout.frontend,
            "restored registrations screen"
        )
    }

    func openServerSettingsFromFrontend() {
        openNativeSettingsFromFrontend()
        tap(app.descendants(matching: .any)[.settingsServerRow].firstMatch, timeout: Timeout.screen, "server row")
    }

    func registerAsNewDeviceFromSettings() {
        let row = app.buttons[.connectionSettingsRegisterAsNewDevice]
        scrollTo(row, "register as new device row")
        tap(row, timeout: Timeout.screen, "register as new device row")
        tap(confirmationButton(labelContaining: "Register"), timeout: Timeout.screen, "register confirmation")
        logIn(in: webViewShowingLogin(timeout: Timeout.frontend))
        let enabled = XCTNSPredicateExpectation(predicate: NSPredicate(format: "isEnabled == true"), object: row)
        XCTAssertEqual(
            XCTWaiter().wait(for: [enabled], timeout: Timeout.frontend),
            .completed,
            "The register as new device row did not finish"
        )
        pause()
    }

    func confirmationButton(labelContaining text: String) -> XCUIElement {
        let predicate = NSPredicate(format: "label CONTAINS[c] %@", text)
        return app.sheets.firstMatch.buttons.matching(predicate).firstMatch
    }

    func scrollTo(_ element: XCUIElement, _ description: String) {
        for _ in 0 ..< 8 where !Self.canTap(element) {
            app.swipeUp()
        }
        XCTAssertTrue(Self.canTap(element), "Could not scroll to the \(description)")
    }

    func waitUntilGone(_ element: XCUIElement, timeout: TimeInterval, _ description: String) {
        let gone = XCTNSPredicateExpectation(predicate: NSPredicate(format: "exists == false"), object: element)
        XCTAssertEqual(
            XCTWaiter().wait(for: [gone], timeout: timeout),
            .completed,
            "The \(description) stayed on screen"
        )
        pause()
    }

    // MARK: - Steps

    func connectThroughManualEntry(to url: String = Instance.url) {
        tap(app.buttons[.onboardingServersManualEntry], timeout: Timeout.screen, "servers list")

        let urlField = app.textFields.firstMatch
        wait(for: urlField, timeout: Timeout.screen, "manual URL entry field")
        type(url, into: urlField, "manual URL entry field")

        tap(app.buttons[.onboardingManualEntryConnect], timeout: Timeout.screen, "connect button")
    }

    func importClientCertificate() {
        let selectFile = app.buttons[.onboardingClientCertificateSelectFile]
        tap(selectFile, timeout: Timeout.frontend, "client certificate screen")

        let prompt = app.alerts.firstMatch
        wait(for: prompt, timeout: Timeout.screen, "certificate password prompt")
        type(Instance.clientCertificatePassword, into: prompt.secureTextFields.firstMatch, "certificate password field")
        let importButton = prompt.buttons.matching(NSPredicate(format: "label CONTAINS[c] 'Import'")).firstMatch
        tap(importButton, timeout: Timeout.screen, "certificate import button")

        waitUntilGone(selectFile, timeout: Timeout.frontend, "client certificate screen")
    }

    func logIn(in loginWebView: XCUIElement? = nil) {
        let webView = loginWebView ?? webViewShowingLogin(timeout: Timeout.frontend)
        wait(for: webView, timeout: Timeout.frontend, "login web view")

        let username = webView.textFields.firstMatch
        wait(for: username, timeout: Timeout.frontend, "username field")
        type(Instance.username, into: username, "username field")
        XCTAssertEqual(username.value as? String, Instance.username, "Username field did not receive the username")

        let password = webView.secureTextFields.firstMatch
        wait(for: password, timeout: Timeout.frontend, "password field")
        type(Instance.password, into: password, "password field")
        XCTAssertEqual(
            (password.value as? String)?.count,
            Instance.password.count,
            "Password field did not receive the whole password"
        )

        // Return submits the form; its button renders inside a shadow root and cannot be tapped.
        password.typeText("\n")
    }

    func nameDevice() {
        // Debug builds prefill the field, so the name only has to be accepted.
        tap(app.buttons[.onboardingDeviceNameSave], timeout: Timeout.frontend, "device name screen")
    }

    func answerPermissions() {
        tap(
            app.buttons[.onboardingLocalOnlyDisclaimerContinue],
            timeout: Timeout.frontend,
            "local access disclaimer"
        )

        tap(app.buttons[.onboardingLocationShare], timeout: Timeout.screen, "location permission screen")
        allowSystemAlert(timeout: Timeout.screen, "location permission alert")

        // Some iOS versions follow the location alert with a second one over the next screen; either
        // answer will do, but it has to be cleared before anything below it can be tapped.
        answerSystemAlertIfPresent(timeout: Timeout.optional)

        guard !Instance.usesHTTPS else { return }

        // The secure level is what keeps the home network step in the flow: the less secure one
        // settles the decision on the spot and jumps straight to completion.
        tap(
            app.buttons[.onboardingLocalAccessSecureOption],
            timeout: Timeout.screen,
            "most secure local access option"
        )
        tap(app.buttons[.onboardingLocalAccessNext], timeout: Timeout.screen, "local access next button")

        tap(app.buttons[.onboardingHomeNetworkBack], timeout: Timeout.screen, "home network back button")
        tap(
            app.buttons[.onboardingLocalAccessSecureOption],
            timeout: Timeout.screen,
            "most secure local access option after going back"
        )
        tap(app.buttons[.onboardingLocalAccessNext], timeout: Timeout.screen, "local access next button again")

        // Prefilled from the network the device reports, which is always "Simulator" here, so the
        // name only has to be accepted. Leaving it empty would stall the flow on a validation alert.
        tap(app.buttons[.onboardingHomeNetworkNext], timeout: Timeout.screen, "home network screen")
    }

    /// On a freshly erased simulator, SpringBoard only starts serving notification settings a few minutes
    /// after booting, and until then nobody's request for them is answered. The app asks once, shortly
    /// after the frontend loads, and only shows its permission request once the answer arrives, so a
    /// flow that gets there first never sees the request. The runner's own request comes back once
    /// SpringBoard is ready.
    private func waitForNotificationServer() {
        let answered = XCTestExpectation(description: "Notification settings answered")
        UNUserNotificationCenter.current().getNotificationSettings { _ in answered.fulfill() }
        XCTAssertEqual(
            XCTWaiter().wait(for: [answered], timeout: Timeout.frontend),
            .completed,
            "The simulator never answered a request for notification settings"
        )
    }

    /// Whether this run has answered the app's notification permission request.
    private(set) var answeredNotificationPermission = false

    /// Allows notifications when the app asks, waiting `timeout` for the request. Returns whether it asked.
    @discardableResult
    func grantNotificationPermission(timeout: TimeInterval = Timeout.screen) -> Bool {
        // The sheet is posted once the frontend has loaded, so the wait for it starts once that has
        // happened rather than covering both and stalling if it never arrives.
        waitForFrontend("frontend")

        let request = app.buttons[.notificationPermissionRequestPrimary]
        guard request.waitForExistence(timeout: timeout) else { return false }

        dismiss(request, "notification permission sheet")
        // Both of the sheet's buttons ask iOS the same question, so the alert always follows.
        allowSystemAlert(timeout: Timeout.screen, "notification permission alert")
        answeredNotificationPermission = true
        return true
    }

    func openNativeSettingsFromFrontend() {
        // The toggle reports a successful tap even when the page swallows it, so the sidebar opening
        // is what confirms it landed.
        tapWebElement(
            labelContaining: "sidebar toggle",
            until: webElement(labelContaining: "settings"),
            timeout: Timeout.frontend,
            "frontend sidebar"
        )
        tapWebElement(labelContaining: "settings", timeout: Timeout.frontend, "frontend sidebar settings entry")

        tapWebElement(labelContaining: "companion app", timeout: Timeout.frontend, "companion app row")
        wait(
            for: app.descendants(matching: .any)[.settingsList],
            timeout: Timeout.screen,
            "native settings screen"
        )
    }

    func webViewShowingLogin(timeout: TimeInterval) -> XCUIElement {
        let deadline = Date().addingTimeInterval(timeout)
        var reloadAt = Date().addingTimeInterval(Timeout.loginReload)
        repeat {
            let webViews = app.webViews.allElementsBoundByIndex
            if let webView = webViews.last(where: { $0.textFields.firstMatch.exists }) {
                return webView
            }
            if Date() >= reloadAt {
                let refresh = app.buttons[.loginRefresh].firstMatch
                if Self.canTap(refresh) {
                    refresh.tap()
                }
                reloadAt = Date().addingTimeInterval(Timeout.loginReload)
            }
            RunLoop.current.run(until: Date().addingTimeInterval(1))
        } while Date() < deadline

        XCTFail("Timed out waiting for a web view showing a login form")
        return app.webViews.firstMatch
    }

    // MARK: - Helpers

    /// The web view is there from the first frame, behind the app's stand-by loader, so it says nothing
    /// about the frontend. The loader only comes down once the frontend reports it has loaded, and goes
    /// back up while the page reloads, as it does when its web content process is terminated.
    func waitForFrontend(_ description: String) {
        wait(for: app.webViews.firstMatch, timeout: Timeout.frontend, description)
        waitUntilGone(
            app.descendants(matching: .any)[.frontendStandBy],
            timeout: Timeout.frontend,
            "loader in front of the \(description)"
        )
    }

    func wait(for element: XCUIElement, timeout: TimeInterval, _ description: String) {
        XCTAssertTrue(element.waitForExistence(timeout: timeout), "Timed out waiting for the \(description)")
    }

    func tap(_ element: XCUIElement, timeout: TimeInterval, _ description: String) {
        wait(for: element, timeout: timeout, description)
        pause()
        element.tap()
    }

    /// Types into a field, waiting for it to actually take keyboard focus first.
    /// A tap on a web view field does not focus it synchronously: the page has to handle the touch
    /// and move focus itself. Typing before that fails outright with "Neither element nor any
    /// descendant has keyboard focus", so the tap is repeated until the keyboard is up.
    func type(_ text: String, into element: XCUIElement, _ description: String) {
        // Always taps at least once, even when the keyboard is already up for a previous field,
        // since that tap is what moves focus to this one.
        var attempts = 0
        repeat {
            element.tap()
            attempts += 1
        } while !app.keyboards.element.waitForExistence(timeout: Timeout.optional) && attempts < 3

        XCTAssertTrue(app.keyboards.element.exists, "Keyboard never came up for the \(description)")
        // The keyboard is still sliding in when it first exists; keys pressed before it settles are dropped.
        RunLoop.current.run(until: Date().addingTimeInterval(0.5))
        element.typeText(text)

        // A web field that still lost characters is cleared and typed into once more.
        if element.elementType != .secureTextField, (element.value as? String) != text,
           let typed = element.value as? String, !typed.isEmpty {
            element.typeText(String(repeating: XCUIKeyboardKey.delete.rawValue, count: typed.count))
            element.typeText(text)
        }
    }

    @discardableResult
    func tapIfPresent(_ element: XCUIElement, timeout: TimeInterval) -> Bool {
        guard element.waitForExistence(timeout: timeout) else { return false }
        element.tap()
        return true
    }

    /// Taps a frontend element, repeating until `target` appears: a tap is swallowed while the page is
    /// still settling. Matched by substring because labels carry badges when there are pending updates.
    func tapWebElement(
        labelContaining text: String,
        until target: XCUIElement,
        timeout: TimeInterval,
        _ description: String
    ) {
        let element = webElement(labelContaining: text)
        wait(for: element, timeout: timeout, description)

        for _ in 0 ..< 3 {
            if Self.canTap(element) {
                element.tap()
            }
            if isHittable(target, within: Timeout.optional) {
                return
            }
        }

        XCTFail("The \(description) did not open")
    }

    func isHittable(_ element: XCUIElement, within timeout: TimeInterval) -> Bool {
        let hittable = XCTNSPredicateExpectation(
            predicate: NSPredicate { object, _ in
                guard let element = object as? XCUIElement else { return false }
                return Self.canTap(element)
            },
            object: element
        )
        return XCTWaiter().wait(for: [hittable], timeout: timeout) == .completed
    }

    static func canTap(_ element: XCUIElement) -> Bool {
        element.exists && !element.frame.isEmpty && element.isHittable
    }

    func webElement(labelContaining text: String) -> XCUIElement {
        let predicate = NSPredicate(format: "label CONTAINS[c] %@", text)
        let webView = app.webViews.firstMatch

        // Links and buttons first: a row's label usually also matches the static text inside it,
        // and tapping that does not activate the row.
        for query in [webView.links, webView.buttons] {
            let element = query.matching(predicate).firstMatch
            if element.exists {
                return element
            }
        }

        return webView.descendants(matching: .any).matching(predicate).firstMatch
    }

    func tapWebElement(labelContaining text: String, timeout: TimeInterval, _ description: String) {
        let element = webElement(labelContaining: text)
        wait(for: element, timeout: timeout, description)

        var scrolls = 0
        while !Self.canTap(element), scrolls < 3 {
            app.webViews.firstMatch.swipeUp()
            scrolls += 1
        }

        element.tap()
    }

    /// Taps until the element is gone: `waitForExistence` returns on the first frame of a presentation,
    /// where the tap lands on the backdrop behind the still-moving screen and is swallowed.
    func dismiss(_ element: XCUIElement, _ description: String) {
        for _ in 0 ..< 3 {
            guard element.exists else { return }
            if Self.canTap(element) {
                element.tap()
            }
            if element.waitForNonExistence(timeout: Timeout.optional) {
                return
            }
        }

        XCTFail("The \(description) stayed on screen")
    }

    /// Allows whatever the alert asks for. The location alert lists "Allow Once" first, which lasts
    /// only until the app is next launched, so the lasting "While Using" answer is taken when offered.
    func allowSystemAlert(timeout: TimeInterval, _ description: String) {
        let allow = NSPredicate(format: "label BEGINSWITH[c] 'Allow'")
        guard let button = systemAlertButton(matching: allow, timeout: timeout) else {
            XCTFail("Timed out waiting for the \(description)")
            return
        }
        let whileUsing = NSPredicate(format: "label CONTAINS[c] 'While Using'")
        let lasting = systemAlertButton(matching: whileUsing, timeout: 1)
        (lasting ?? button).tap()
    }

    @discardableResult
    func answerSystemAlertIfPresent(timeout: TimeInterval) -> Bool {
        guard let button = systemAlertButton(matching: NSPredicate(value: true), timeout: timeout) else {
            return false
        }
        button.tap()
        return true
    }

    func systemAlertButton(matching predicate: NSPredicate, timeout: TimeInterval) -> XCUIElement? {
        let hosted = springboard.alerts.firstMatch.buttons.matching(predicate).firstMatch
        if hosted.waitForExistence(timeout: timeout) {
            return hosted
        }

        // Not every iOS version presents these out of SpringBoard; an in-app alert has been up since
        // the wait above began, so this only needs long enough to resolve.
        let inApp = app.alerts.firstMatch.buttons.matching(predicate).firstMatch
        return inApp.waitForExistence(timeout: Timeout.optional) ? inApp : nil
    }
}

extension XCUIElementQuery {
    subscript(identifier: AccessibilityIdentifier) -> XCUIElement {
        self[identifier.rawValue]
    }
}
