@testable import HomeAssistant
@testable import Shared
import XCTest

@MainActor
final class AppSettingsSnapshotTests: XCTestCase {
    func testNotifyOnLocalPushStateChangesIsCapturedAndApplied() {
        let original = Current.settingsStore.notifyOnLocalPushStateChanges
        defer { Current.settingsStore.notifyOnLocalPushStateChanges = original }

        Current.settingsStore.notifyOnLocalPushStateChanges = true
        XCTAssertEqual(AppSettingsSnapshot.capture().notifyOnLocalPushStateChanges, true)

        // An otherwise empty snapshot only touches this one setting, so applying it cannot
        // re-fire the privacy, location or app icon observers of the test host.
        Current.settingsStore.notifyOnLocalPushStateChanges = false
        var snapshot = AppSettingsSnapshot()
        snapshot.notifyOnLocalPushStateChanges = true
        snapshot.apply()
        XCTAssertTrue(Current.settingsStore.notifyOnLocalPushStateChanges)
    }

    func testWidgetTileActionDefaultsAreCapturedAndApplied() {
        let original = Current.settingsStore.widgetTileActionDefaults
        defer { Current.settingsStore.widgetTileActionDefaults = original }
        let defaults = WidgetTileActionDefaults(iconAction: .moreInfoDialog, tapAction: .toggle)

        Current.settingsStore.widgetTileActionDefaults = defaults
        XCTAssertEqual(AppSettingsSnapshot.capture().widgetTileActionDefaults, defaults)

        Current.settingsStore.widgetTileActionDefaults = .builtIn
        var snapshot = AppSettingsSnapshot()
        snapshot.widgetTileActionDefaults = defaults
        snapshot.apply()
        XCTAssertEqual(Current.settingsStore.widgetTileActionDefaults, defaults)
    }

    func testNativeAudioPreferenceIsCapturedAndApplied() {
        let original = Current.settingsStore.preferNativeAudioPlayer
        defer { Current.settingsStore.preferNativeAudioPlayer = original }

        Current.settingsStore.preferNativeAudioPlayer = true
        XCTAssertTrue(AppSettingsSnapshot.capture().preferNativeAudioPlayer ?? false)

        Current.settingsStore.preferNativeAudioPlayer = false
        var snapshot = AppSettingsSnapshot()
        snapshot.preferNativeAudioPlayer = true
        snapshot.apply()
        XCTAssertTrue(Current.settingsStore.preferNativeAudioPlayer)
    }

    func testHomeAssistantPlaybackControlIsCapturedAndApplied() {
        let original = Current.settingsStore.allowHomeAssistantPlaybackControl
        defer { Current.settingsStore.allowHomeAssistantPlaybackControl = original }

        Current.settingsStore.allowHomeAssistantPlaybackControl = true
        XCTAssertTrue(AppSettingsSnapshot.capture().allowHomeAssistantPlaybackControl ?? false)

        Current.settingsStore.allowHomeAssistantPlaybackControl = false
        var snapshot = AppSettingsSnapshot()
        snapshot.allowHomeAssistantPlaybackControl = true
        snapshot.apply()
        XCTAssertTrue(Current.settingsStore.allowHomeAssistantPlaybackControl)
    }
}
