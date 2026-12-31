@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The onboarding connection error screen hands over the logs when its button is tapped.
///
/// `.sharedState`: the archive is built on another queue, which reads the app's own environment.
@Suite(.sharedState)
@MainActor
struct OnboardingErrorViewLogsExportTests {
    @Test func theLogsCanBeShared() async {
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = false
        defer { Current.isCatalyst = previousCatalyst }
        let driver = await SwiftUIScreenDriver.show(
            OnboardingErrorView(error: URLError(.timedOut)),
            size: CGSize(width: 390, height: 1200),
            inNavigationStack: false
        )
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }

        let tapped = await driver.tapButton(titled: Current.Log.exportTitle)
        #expect(tapped)

        let shared = await driver.waitUntil(timeout: 30) { driver.presented is UIActivityViewController }
        #expect(shared)
    }
}
