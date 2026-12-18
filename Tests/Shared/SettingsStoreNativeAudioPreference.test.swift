@testable import Shared
import SharedTesting
import XCTest

final class SettingsStoreNativeAudioPreferenceTests: XCTestCase {
    func testDefaultsToBrowserAndPersistsNativePreference() {
        let store = Current.settingsStore
        let original = store.prefs.object(forKey: "preferNativeAudioPlayer")
        defer {
            if let original {
                store.prefs.set(original, forKey: "preferNativeAudioPlayer")
            } else {
                store.prefs.removeObject(forKey: "preferNativeAudioPlayer")
            }
        }

        store.prefs.removeObject(forKey: "preferNativeAudioPlayer")
        XCTAssertFalse(store.preferNativeAudioPlayer)

        store.preferNativeAudioPlayer = true
        XCTAssertTrue(store.preferNativeAudioPlayer)
    }

    func testHomeAssistantPlaybackControlIsOptInAndPersists() {
        let store = Current.settingsStore
        let original = store.prefs.object(forKey: "allowHomeAssistantPlaybackControl")
        defer {
            if let original {
                store.prefs.set(original, forKey: "allowHomeAssistantPlaybackControl")
            } else {
                store.prefs.removeObject(forKey: "allowHomeAssistantPlaybackControl")
            }
        }

        store.prefs.removeObject(forKey: "allowHomeAssistantPlaybackControl")
        XCTAssertFalse(store.allowHomeAssistantPlaybackControl)

        store.allowHomeAssistantPlaybackControl = true
        XCTAssertTrue(store.allowHomeAssistantPlaybackControl)
    }
}
