@testable import HomeAssistant
import Shared
import SwiftUI
import Testing

/// The environment values resolve to the app's own scene and notification managers unless a view
/// is given others.
@MainActor
struct SceneManagerEnvironmentKeyTests {
    @Test func theDefaultsAreTheAppsManagers() {
        let values = EnvironmentValues()

        #expect(values.sceneManager === Current.sceneManager)
        #expect(values.notificationManager === Current.notificationManager)
    }

    @Test func aViewCanBeGivenItsOwnManagers() {
        var values = EnvironmentValues()
        let sceneManager = SceneManager()
        let notificationManager = NotificationManager()

        values.sceneManager = sceneManager
        values.notificationManager = notificationManager

        #expect(values.sceneManager === sceneManager)
        #expect(values.notificationManager === notificationManager)
    }
}
