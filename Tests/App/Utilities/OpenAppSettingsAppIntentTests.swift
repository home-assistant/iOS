@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

@MainActor
@Suite(.sharedState)
struct OpenAppSettingsAppIntentTests {
    /// On a Mac the settings are a window of their own.
    @Test func settingsOpenInTheirWindowOnAMac() async throws {
        Current.isMac = true
        let sceneManager = Current.sceneManager
        let previousApplication = sceneManager.application
        let spy = SpySceneSessionActivator()
        spy.connectedScenes = []
        sceneManager.application = { spy }
        defer { sceneManager.application = previousApplication }

        _ = try await OpenAppSettingsAppIntent().perform()

        let request = try #require(spy.requests.first)
        #expect(spy.requests.count == 1)
        #expect(request.userActivity?.activityType == SceneActivity.settings.activityIdentifier)
    }
}
