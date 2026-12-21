import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// What the built-in pages ask of the app: addresses on the server, and the words they say.
@MainActor
struct NativeHomePagesHostTests {
    @Test(arguments: [
        (
            "https://ha.example.com",
            "/media/local/a.mp3?authSig=x",
            "https://ha.example.com/media/local/a.mp3?authSig=x"
        ),
        (
            "https://example.com/ha",
            "/media/local/a.mp3?authSig=x",
            "https://example.com/ha/media/local/a.mp3?authSig=x"
        ),
        ("https://example.com/ha/", "/api/image/a", "https://example.com/ha/api/image/a"),
        ("https://example.com/ha", "local/b%20c.png", "https://example.com/ha/local/b%20c.png"),
    ])
    func aServerPathStaysUnderTheServersAddress(base: String, path: String, expected: String) throws {
        let base = try #require(URL(string: base))
        #expect(NativeHomeViewModel.serverURL(path, base: base)?.absoluteString == expected)
    }

    @Test func countsAgreeWithTheirNumber() {
        let strings = DashboardPanelStrings.app
        #expect(strings.historyShowResults(1) == "Show 1 result")
        #expect(strings.historyShowResults(3) == "Show 3 results")
        #expect(strings.historyTargetEntitiesCount(1) == "1 entity")
        #expect(strings.historyTargetEntitiesCount(2) == "2 entities")
    }

    @Test func theProfileSaysItLeadsToTheAppsSettings() {
        let strings = DashboardPanelStrings.app
        #expect(strings.profileLogOut == L10n.NativeHome.Profile.serverSettings)
        #expect(strings.profileLogOutTitle == L10n.NativeHome.Profile.serverSettingsTitle)
        #expect(strings.profileLogOutText == L10n.NativeHome.Profile.serverSettingsText)
    }
}
