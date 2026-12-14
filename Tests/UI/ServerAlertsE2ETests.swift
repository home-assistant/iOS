import XCTest

/// Drives the security alerts the app reads from alerts.home-assistant.io against a real Home
/// Assistant: the toast and the notification an alert raises at launch, how many launches show it,
/// that it stays until tapped or swiped away, where its link goes, and the Alerts entry in Settings
/// with its list of the alerts that concern the user's servers.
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
    /// Different hosts, since Safari's address field shows only the host of the page it opened.
    private static let applyingHost = "alerts.home-assistant.io"
    private static let notApplyingHost = "www.home-assistant.io"

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
        app = XCUIApplication()
        // Setting up runs with no alerts, so only the launches the test counts can show one.
        app.launchArguments = E2EFlow.launchArguments + ["-E2E_ALERTS_URL", Self.emptyFeedURL]
        app.launch()
        flow = E2EFlow(app: app)
    }

    func testAnAlertForTheServersCoreIsShownTwiceNotifiedOnceAndListedFirstInSettings() {
        flow.onboard()
        // The app asks for notification permission a few seconds after the frontend loads, on every launch
        // until it is answered, but cannot when something else is on screen at that moment.
        if !flow.answeredNotificationPermission {
            relaunch()
            XCTAssertTrue(
                flow.grantNotificationPermission(timeout: E2EFlow.Timeout.frontend),
                "The app never asked for notification permission, so the alert could not be notified"
            )
        }
        app.launchArguments = E2EFlow.launchArguments + ["-E2E_ALERTS_URL", feedURL()]
        let toast = app.descendants(matching: .any)[applyingID]
        let otherToast = app.descendants(matching: .any)[notApplyingID]
        let safari = XCUIApplication(bundleIdentifier: "com.apple.mobilesafari")

        // The first launch that knows the server shows the alert for its Core version, not the one listed
        // ahead of it in the feed, and tapping it opens that alert's own link.
        relaunch()
        flow.wait(for: toast, timeout: E2EFlow.Timeout.frontend, "alert toast on the first launch")
        XCTAssertTrue(toast.label.contains(applyingMessage), "Toast reads \"\(toast.label)\"")
        XCTAssertFalse(otherToast.exists, "The alert for other Core versions showed")
        toast.tap()
        XCTAssertTrue(
            safari.wait(for: .runningForeground, timeout: E2EFlow.Timeout.screen),
            "The alert's link did not open"
        )
        let address = safari.textFields.firstMatch
        flow.wait(for: address, timeout: E2EFlow.Timeout.screen, "Safari's address field")
        XCTAssertTrue(
            (address.value as? String)?.contains(Self.applyingHost) == true,
            "Safari opened \(address.value ?? "nothing") instead of the alert's link"
        )

        // That launch also posted it as a notification.
        XCTAssertFalse(notificationCenterEntries(containing: applyingMessage).isEmpty, "The alert was not notified")

        // The second launch shows it again and the third does not, and neither posts the notification again.
        // A repost would replace the first entry rather than add one, so it is told apart by its age: the
        // first is left to grow older than "now" before the second launch.
        let firstNotified = Date()
        RunLoop.current.run(until: firstNotified.addingTimeInterval(65))
        relaunch()
        flow.wait(for: toast, timeout: E2EFlow.Timeout.frontend, "alert toast on the second launch")
        XCTAssertFalse(otherToast.exists, "The alert for other Core versions showed")
        // It stays until the user deals with it, and swiping it up into the Dynamic Island puts it away.
        XCTAssertFalse(toast.waitForNonExistence(timeout: 15), "The alert went away on its own")
        toast.swipeUp()
        XCTAssertTrue(
            toast.waitForNonExistence(timeout: E2EFlow.Timeout.screen),
            "Swiping the alert up did not dismiss it"
        )
        assertNotNotifiedAgain("on the second launch")
        relaunch()
        flow.wait(for: app.webViews.firstMatch, timeout: E2EFlow.Timeout.frontend, "frontend on the third launch")
        XCTAssertFalse(toast.waitForExistence(timeout: E2EFlow.Timeout.screen), "The alert showed a third time")
        XCTAssertFalse(otherToast.exists, "The alert for other Core versions showed")
        assertNotNotifiedAgain("on the third launch")

        // While it is less than a week old, Alerts leads Settings, above the servers.
        app.activate()
        flow.openNativeSettingsFromFrontend()
        let alertsRow = app.descendants(matching: .any)[.settingsAlerts]
        let serverRow = app.descendants(matching: .any)[.settingsServerRow]
        flow.wait(for: alertsRow, timeout: E2EFlow.Timeout.screen, "Alerts row")
        flow.wait(for: serverRow, timeout: E2EFlow.Timeout.screen, "server row")
        XCTAssertLessThan(alertsRow.frame.minY, serverRow.frame.minY, "Alerts is not above the servers")
        let serverRowLabel = serverRow.label

        // The Alerts screen lists the alert badged with the server it covers, and leaves out the one for
        // other versions.
        flow.tap(alertsRow, timeout: E2EFlow.Timeout.screen, "Alerts row")
        let listed = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", applyingMessage)).firstMatch
        flow.wait(for: listed, timeout: E2EFlow.Timeout.screen, "the alert in the Alerts list")
        // The badge's identifier reaches its icon and text alike: the text carries the server's name.
        let badge = app.staticTexts[.alertsServerBadge]
        flow.wait(for: badge, timeout: E2EFlow.Timeout.screen, "the affected server's badge")
        XCTAssertFalse(badge.label.isEmpty)
        XCTAssertTrue(serverRowLabel.contains(badge.label), "Badge \"\(badge.label)\" does not name the server")
        let other = app.staticTexts.matching(NSPredicate(format: "label CONTAINS %@", notApplyingMessage)).firstMatch
        XCTAssertFalse(other.exists, "The alert for other Core versions is listed")
    }

    // MARK: - Helpers

    /// A cold launch, which is when the app checks for alerts.
    private func relaunch() {
        app.terminate()
        app.launch()
    }

    /// The labels of the Notification Center entries mentioning `text`, read by pulling Notification
    /// Center down over whatever is on screen and closing it again.
    private func notificationCenterEntries(containing text: String) -> [String] {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let top = springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.005))
        top.press(
            forDuration: 0.1,
            thenDragTo: springboard.coordinate(withNormalizedOffset: CGVector(dx: 0.25, dy: 0.7))
        )
        let entries = springboard.descendants(matching: .any).matching(NSPredicate(format: "label CONTAINS %@", text))
        _ = entries.firstMatch.waitForExistence(timeout: E2EFlow.Timeout.screen)
        let labels = entries.allElementsBoundByIndex.map(\.label)
        XCUIDevice.shared.press(.home)
        return labels
    }

    /// The first notification is still the only one, and is no longer reported as posted "now".
    private func assertNotNotifiedAgain(_ when: String) {
        let entries = notificationCenterEntries(containing: applyingMessage)
        XCTAssertFalse(entries.isEmpty, "The alert's notification is gone \(when)")
        for label in entries {
            XCTAssertFalse(
                label.components(separatedBy: ", ").contains("now"),
                "The alert was notified again \(when): \(label)"
            )
        }
    }

    private static let emptyFeedURL = "data:application/json;base64,\(Data("[]".utf8).base64EncodedString())"

    /// The feed, dated yesterday so the alert counts as recent.
    private func feedURL() -> String {
        let date = ISO8601DateFormatter().string(from: Date().addingTimeInterval(-24 * 60 * 60))
        let anyVersion: [String: Any] = ["min": NSNull(), "max": NSNull()]
        // The alert for other versions comes first: the app shows the first alert that applies, so a
        // broken version check would show this one.
        let alerts: [[String: Any]] = [
            [
                "id": notApplyingID,
                "date": date,
                "url": "https://\(Self.notApplyingHost)/",
                "message": notApplyingMessage,
                "admin_only": false,
                "ios": anyVersion,
                "android": anyVersion,
                "core": ["min": NSNull(), "max": "2020.1.0"],
            ],
            [
                "id": applyingID,
                "date": date,
                "url": "https://\(Self.applyingHost)/",
                "message": applyingMessage,
                "admin_only": true,
                "ios": anyVersion,
                "android": anyVersion,
                "core": ["min": "2020.1.0", "max": NSNull()],
            ],
        ]
        // Only fails for values JSON cannot hold, which the literal above never contains.
        let data = try! JSONSerialization.data(withJSONObject: alerts)
        return "data:application/json;base64,\(data.base64EncodedString())"
    }
}
