@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// Pins the warning shown before Native Home is turned on, and checks that each of its buttons reports
/// the right choice.
@MainActor
struct NativeHomeWarningViewTests {
    @Test func snapshot() {
        assertLightDarkSnapshots(of: NativeHomeWarningView(onConfirm: {}, onCancel: {}))
    }

    /// Shows the warning, taps the button titled `title`, and returns which callbacks ran.
    private func tap(_ title: String) async -> (confirmed: Int, cancelled: Int) {
        var confirmed = 0
        var cancelled = 0
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeWarningView(onConfirm: { confirmed += 1 }, onCancel: { cancelled += 1 }),
            size: CGSize(width: 390, height: 1400),
            inNavigationStack: false
        )
        defer { driver.close() }
        await driver.tapButton(titled: title)
        return (confirmed, cancelled)
    }

    @Test func confirmTurnsNativeHomeOn() async {
        let result = await tap(L10n.Settings.AppLabs.NativeHome.Warning.confirm)
        #expect(result.confirmed == 1)
        #expect(result.cancelled == 0)
    }

    @Test func cancelLeavesNativeHomeOff() async {
        let result = await tap(L10n.cancelLabel)
        #expect(result.confirmed == 0)
        #expect(result.cancelled == 1)
    }
}
