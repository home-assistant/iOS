@testable import HomeAssistant
import Shared
import SharedTesting
import Testing
import UIKit

/// A home screen quick action that arrives while the app is running goes through the coordinator's
/// URL handling, and reports back whether it was handled.
///
/// `.sharedState`: the action waits for the app's scene manager to have a coordinator.
@Suite(.sharedState)
@MainActor
struct QuickActionWindowSceneDelegateTests {
    @Test func anUnknownQuickActionReportsThatItWasNotHandled() async throws {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let coordinator = MockAppCoordinator()
        let previousCoordinator = Current.sceneManager.appCoordinator.value
        Current.sceneManager.registerAppCoordinator(coordinator)
        defer {
            if let previousCoordinator {
                Current.sceneManager.registerAppCoordinator(previousCoordinator)
            }
        }
        let sut = QuickActionWindowSceneDelegate()
        var handled: Bool?

        sut.windowScene(
            scene,
            performActionFor: UIApplicationShortcutItem(type: "not.a.quick.action", localizedTitle: "Unknown"),
            completionHandler: { handled = $0 }
        )

        let deadline = Date().addingTimeInterval(30)
        while handled == nil, Date() < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(handled == false)
        withExtendedLifetime(coordinator) {}
    }
}
