import XCTest

/// Drives the security alerts the app reads from alerts.home-assistant.io against a real Home
/// Assistant: the toast and the notification an alert raises at launch, how many launches show it,
/// where its link goes, and the Alerts entry in Settings.
///
/// The feed is the test's own, handed to the app as a `data:` URL through `-E2E_ALERTS_URL`, so a run
/// depends neither on what the project publishes that day nor on which Core version is installed: one
/// admin-only alert covers every Core since 2020, which the fixture's administrator always runs, and
/// the other covers none.
final class ServerAlertsE2ETests: XCTestCase {
    private var app: XCUIApplication!
    private var flow: E2EFlow!

    /// Unique per run: the app remembers which alerts it has shown and notified.
    private let applyingID = "e2e-applies-\(UUID().uuidString)"
    private let notApplyingID = "e2e-does-not-apply-\(UUID().uuidString)"
    private let applyingMessage = "E2E: update Home Assistant Core to address a security vulnerability."
    private let notApplyingMessage = "E2E: only Home Assistant Core 2020.1 and older are affected."

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = E2EFlow.launchArguments + ["-E2E_ALERTS_URL", feedURL()]
        app.launch()
        flow = E2EFlow(app: app)
    }

    func testAnAlertForTheServersCoreIsShownTwiceNotifiedOnceAndListedFirstInSettings() {
        flow.onboard()
        flow.grantNotificationPermission()

        // The first launch that knows the server shows the alert, and tapping it opens its link.
        relaunch()
        let toast = app.descendants(matching: .any)[applyingID]
        flow.wait(for: toast, timeout: E2EFlow.Timeout.frontend, "alert toast on the first launch")
        XCTAssertTrue(toast.label.contains(applyingMessage), "Toast reads \"\(toast.label)\"")
        XCTAssertFalse(app.descendants(matching: .any)[notApplyingID].exists, "An alert for other versions showed")
        toast.tap()
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")
        XCTAssertTrue(
            safari.wait(for: .runningForeground, timeout: E2EFlow.Timeout.screen),
            "The alert's link did not open"
        )

        // That launch also posted it as a notification.
        XCTAssertTrue(
            notificationCenterShows(applyingMessage),
            "The alert's notification is not in Notification Center"
        )

        // The second launch shows it again; the third does not.
        relaunch()
        flow.wait(for: toast, timeout: E2EFlow.Timeout.frontend, "alert toast on the second launch")
        relaunch()
        flow.wait(for: app.webViews.firstMatch, timeout: E2EFlow.Timeout.frontend, "frontend on the third launch")
        XCTAssertFalse(toast.waitForExistence(timeout: E2EFlow.Timeout.screen), "The alert showed a third time")

        // While it is less than a week old, Alerts leads Settings, above the servers.
        flow.openNativeSettingsFromFrontend()
        let alertsRow = app.descendants(matching: .any)[.settingsAlerts]
        let serverRow = app.descendants(matching: .any)[.settingsServerRow]
        flow.wait(for: alertsRow, timeout: E2EFlow.Timeout.screen, "Alerts row")
        flow.wait(for: serverRow, timeout: E2EFlow.Timeout.screen, "server row")
        XCTAssertLessThan(alertsRow.frame.minY, serverRow.frame.minY, "Alerts is not above the servers")

        // The Alerts screen lists every alert, including the one for other versions.
        flow.tap(alertsRow, timeout: E2EFlow.Timeout.screen, "Alerts row")
        for message in [applyingMessage, notApplyingMessage] {
            let row = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", message)).firstMatch
            flow.wait(for: row, timeout: E2EFlow.Timeout.screen, "\"\(message)\" in the Alerts list")
        }
    }

    // MARK: - Helpers

    /// A cold launch, which is when the app checks for alerts.
    private func relaunch() {
        app.terminate()
        app.launch()
    }

    /// Pulls Notification Center down over whatever is on screen and closes it again.
    private func notificationCenterShows(_ text: String) -> Bool {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let top = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.005))
        top.press(
            forDuration: 0.1,
            thenDragTo: springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.7))
        )
        let entry = springboard.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", text))
            .firstMatch
        let shown = entry.waitForExistence(timeout: E2EFlow.Timeout.screen)
        XCUIDevice.shared.press(.home)
        return shown
    }

    /// The feed, dated yesterday so the alert counts as recent.
    private func feedURL() -> String {
        let date = ISO8601DateFormatter().string(from: Date().addingTimeInterval(-24 * 60 * 60))
        let anyVersion: [String: Any] = ["min": NSNull(), "max": NSNull()]
        let alerts: [[String: Any]] = [
            [
                "id": applyingID,
                "date": date,
                "url": "https://alerts.home-assistant.io/",
                "message": applyingMessage,
                "admin_only": true,
                "ios": anyVersion,
                "android": anyVersion,
                "core": ["min": "2020.1.0", "max": NSNull()],
            ],
            [
                "id": notApplyingID,
                "date": date,
                "url": "https://alerts.home-assistant.io/",
                "message": notApplyingMessage,
                "admin_only": false,
                "ios": anyVersion,
                "android": anyVersion,
                "core": ["min": NSNull(), "max": "2020.1.0"],
            ],
        ]
        // Only fails for values JSON cannot hold, which the literal above never contains.
        let data = try! JSONSerialization.data(withJSONObject: alerts)
        return "data:application/json;base64,\(data.base64EncodedString())"
    }
}
