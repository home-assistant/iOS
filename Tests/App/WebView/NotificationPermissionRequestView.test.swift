@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SnapshotTesting
import SwiftUI
import Testing

@Suite(.sharedState)
struct NotificationPermissionRequestViewTests {
    /// Once the system's prompt is answered, whatever the answer, the app does not ask again.
    @MainActor @Test func answeringThePromptIsRemembered() async {
        let previous = Current.settingsStore.notificationPermissionPromptAnswered
        defer { Current.settingsStore.notificationPermissionPromptAnswered = previous }
        Current.settingsStore.notificationPermissionPromptAnswered = false

        var view = NotificationPermissionRequestView()
        view.requestAuthorization = { answer in answer(false, URLError(.cancelled)) }
        let driver = await SwiftUIScreenDriver.show(view)
        defer { driver.close() }

        await #expect(driver.tapButton(titled: L10n.Permission.Notification.secondaryButton))
        #expect(Current.settingsStore.notificationPermissionPromptAnswered)
    }

    /// The prompt is sheet content now, so it is rendered at a sheet's medium height rather than full
    /// screen.
    @MainActor @Test func sheetContentSnapshot() async throws {
        guard #available(iOS 18.0, *) else { return }

        assertLightDarkSnapshots(
            of: AnyView(NotificationPermissionRequestView()),
            layout: .fixed(width: 390, height: 420),
            named: "notification-permission-sheet"
        )
    }

    /// In compact height the sheet fills the screen, so the content keeps the horizontal safe area.
    @MainActor @Test func compactHeightSnapshot() async throws {
        guard #available(iOS 18.0, *) else { return }

        assertLightDarkSnapshots(
            of: AnyView(NotificationPermissionRequestView().environment(\.verticalSizeClass, .compact)),
            layout: .fixed(width: 390, height: 420),
            named: "notification-permission-sheet-compact"
        )
    }
}
