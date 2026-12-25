@testable import Shared
import SharedTesting
import XCTest

final class SettingsStoreNativeAudioPreferenceTests: XCTestCase {
    func testDefaultsToBrowserAndPersistsNativePreference() {
        let settings = PrivateSettingsStore()
        defer { settings.restore() }
        let store = Current.settingsStore

        XCTAssertFalse(store.preferNativeAudioPlayer)

        store.preferNativeAudioPlayer = true
        XCTAssertTrue(SettingsStore(prefs: settings.prefs).preferNativeAudioPlayer)
    }

    func testHomeAssistantPlaybackControlIsOptInAndPersists() {
        let settings = PrivateSettingsStore()
        defer { settings.restore() }
        let store = Current.settingsStore

        XCTAssertFalse(store.allowHomeAssistantPlaybackControl)

        store.allowHomeAssistantPlaybackControl = true
        XCTAssertTrue(SettingsStore(prefs: settings.prefs).allowHomeAssistantPlaybackControl)
    }
}
