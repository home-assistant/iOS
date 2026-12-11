@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UserNotifications

/// The app registers only its own categories: `DYNAMIC`, which the notification content extension
/// fills with the payload's actions, plus the ones the fastlane screenshots use.
/// Shared state: sets the host app's notification categories (restored afterwards).
@Suite(.sharedState)
@MainActor
struct NotificationCategoryRegistrarTests {
    @Test func dynamicCategoryShowsALoadingActionUntilTheExtensionLoads() throws {
        let categories = NotificationCategoryRegistrar.categories(isCatalyst: false, appConfiguration: .release)

        #expect(categories.map(\.identifier) == ["DYNAMIC"])
        let dynamic = try #require(categories.first)
        #expect(dynamic.actions.map(\.identifier) == ["LOADING"])
        #expect(dynamic.actions.map(\.title) == [L10n.NotificationService.loadingDynamicActions])
    }

    @Test func dynamicCategoryHasNoPlaceholderOnMac() throws {
        let categories = NotificationCategoryRegistrar.categories(isCatalyst: true, appConfiguration: .release)

        let dynamic = try #require(categories.first { $0.identifier == "DYNAMIC" })
        #expect(dynamic.actions.isEmpty)
    }

    @Test func fastlaneScreenshotsAlsoGetTheCameraAndMapCategories() {
        let categories = NotificationCategoryRegistrar.categories(
            isCatalyst: false,
            appConfiguration: .fastlaneSnapshot
        )

        #expect(Set(categories.map(\.identifier)) == ["DYNAMIC", "CAMERA", "MAP"])
    }

    @Test func registerHandsTheCategoriesToTheSystem() async throws {
        let center = UNUserNotificationCenter.current()
        let previousCategories = await center.notificationCategories()
        defer { center.setNotificationCategories(previousCategories) }
        center.setNotificationCategories([])

        NotificationCategoryRegistrar.register()

        var registered: Set<UNNotificationCategory> = []
        let deadline = Date().addingTimeInterval(30)
        while !registered.contains(where: { $0.identifier == "DYNAMIC" }), Date() < deadline {
            try await Task.sleep(nanoseconds: 20_000_000)
            registered = await center.notificationCategories()
        }
        #expect(registered.contains { $0.identifier == "DYNAMIC" })
    }
}
