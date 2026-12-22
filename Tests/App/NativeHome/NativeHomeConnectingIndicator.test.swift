@testable import HomeAssistant
import SwiftUI
import Testing
import UIKit

/// While the server has yet to answer, a spinner stands in the bar's menu; once it has, the menu
/// is back.
@MainActor
struct NativeHomeConnectingIndicatorTests {
    private static let menuLabel = "Menu"

    private func show(message: String?) async -> SwiftUIScreenDriver {
        await SwiftUIScreenDriver.show(
            Text(verbatim: Self.menuLabel)
                .modifier(NativeHomeConnectingIndicator(message: message)),
            inNavigationStack: false
        )
    }

    @Test func aSpinnerStandsInTheMenusPlaceWhileTheServerHasYetToAnswer() async {
        let driver = await show(message: "Connecting…")
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains("Connecting…"))
        #expect(!labels.contains(Self.menuLabel))
    }

    @Test func theMenuIsBackOnceTheServerHasAnswered() async {
        let driver = await show(message: nil)
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(Self.menuLabel))
        #expect(!labels.contains("Connecting…"))
    }
}
