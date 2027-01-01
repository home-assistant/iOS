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

    /// The tabs are tinted in the user's colour, which is not the spinner's.
    @Test func theSpinnerKeepsTheSystemsColour() async throws {
        let driver = await SwiftUIScreenDriver.show(
            Text(verbatim: Self.menuLabel)
                .modifier(NativeHomeConnectingIndicator(message: "Connecting…"))
                .tint(.red),
            inNavigationStack: false
        )
        defer { driver.close() }
        let spinner = try #require(driver.views(of: UIActivityIndicatorView.self).first)
        // A grey, as red as it is blue.
        var red: CGFloat = 0, blue: CGFloat = 0
        spinner.color.resolvedColor(with: spinner.traitCollection).getRed(&red, green: nil, blue: &blue, alpha: nil)
        #expect(abs(red - blue) < 0.1)
    }

    @Test func theMenuIsBackOnceTheServerHasAnswered() async {
        let driver = await show(message: nil)
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(Self.menuLabel))
        #expect(!labels.contains("Connecting…"))
    }
}
