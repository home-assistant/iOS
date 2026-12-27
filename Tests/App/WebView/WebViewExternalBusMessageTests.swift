@testable import HomeAssistant
@testable import Shared
import XCTest

final class WebViewExternalBusMessageTests: XCTestCase {
    func testExternalBusMessageKeys() {
        XCTAssertEqual(WebViewExternalBusMessage.configGet.rawValue, "config/get")
        XCTAssertEqual(WebViewExternalBusMessage.configScreenShow.rawValue, "config_screen/show")
        XCTAssertEqual(WebViewExternalBusMessage.haptic.rawValue, "haptic")
        XCTAssertEqual(WebViewExternalBusMessage.connectionStatus.rawValue, "connection-status")
        XCTAssertEqual(WebViewExternalBusMessage.frontendLoaded.rawValue, "frontend/loaded")
        XCTAssertEqual(WebViewExternalBusMessage.tagRead.rawValue, "tag/read")
        XCTAssertEqual(WebViewExternalBusMessage.tagWrite.rawValue, "tag/write")
        XCTAssertEqual(WebViewExternalBusMessage.themeUpdate.rawValue, "theme-update")
        XCTAssertEqual(WebViewExternalBusMessage.matterCommission.rawValue, "matter/commission")
        XCTAssertEqual(WebViewExternalBusMessage.matterShareDevice.rawValue, "matter/share_device")
        XCTAssertEqual(WebViewExternalBusMessage.threadImportCredentials.rawValue, "thread/import_credentials")
        XCTAssertEqual(WebViewExternalBusMessage.barCodeScanner.rawValue, "bar_code/scan")
        XCTAssertEqual(WebViewExternalBusMessage.barCodeScannerClose.rawValue, "bar_code/close")
        XCTAssertEqual(WebViewExternalBusMessage.barCodeScannerNotify.rawValue, "bar_code/notify")
        XCTAssertEqual(
            WebViewExternalBusMessage.threadStoreCredentialInAppleKeychain.rawValue,
            "thread/store_in_platform_keychain"
        )
        XCTAssertEqual(
            WebViewExternalBusMessage.assistShow.rawValue,
            "assist/show"
        )
        XCTAssertEqual(
            WebViewExternalBusMessage.assistSettings.rawValue,
            "assist/settings"
        )
        XCTAssertEqual(WebViewExternalBusMessage.scanForImprov.rawValue, "improv/scan")
        XCTAssertEqual(WebViewExternalBusMessage.improvConfigureDevice.rawValue, "improv/configure_device")
        XCTAssertEqual(WebViewExternalBusMessage.focusElement.rawValue, "focus_element")
        XCTAssertEqual(WebViewExternalBusMessage.toastShow.rawValue, "toast/show")
        XCTAssertEqual(WebViewExternalBusMessage.toastHide.rawValue, "toast/hide")
        XCTAssertEqual(WebViewExternalBusMessage.entityAddToGetActions.rawValue, "entity/add_to/get_actions")
        XCTAssertEqual(WebViewExternalBusMessage.entityAddTo.rawValue, "entity/add_to")
        XCTAssertEqual(WebViewExternalBusMessage.cameraPlayerShow.rawValue, "camera/show")
        XCTAssertEqual(WebViewExternalBusMessage.webRTCStreamStart.rawValue, "webrtc/stream/start")
        XCTAssertEqual(WebViewExternalBusMessage.webRTCStreamStop.rawValue, "webrtc/stream/stop")
        XCTAssertEqual(
            WebViewExternalBusMessage.frontendReloadAndClearCache.rawValue,
            "frontend/reload_and_clear_cache"
        )

        XCTAssertEqual(WebViewExternalBusMessage.sidebarShow.rawValue, "sidebar/show")
        XCTAssertEqual(WebViewExternalBusMessage.moreInfoOpened.rawValue, "more_info/opened")
        XCTAssertEqual(WebViewExternalBusMessage.moreInfoClosed.rawValue, "more_info/closed")
        XCTAssertEqual(WebViewExternalBusMessage.entityControlled.rawValue, "entity/controlled")

        XCTAssertEqual(WebViewExternalBusMessage.allCases.count, 32)
    }

    func testExternalBusOutgoingMessageKeys() {
        XCTAssertEqual(WebViewExternalBusOutgoingMessage.showSidebar.rawValue, "sidebar/show")
        XCTAssertEqual(WebViewExternalBusOutgoingMessage.showAutomationEditor.rawValue, "automation/editor/show")
        XCTAssertEqual(WebViewExternalBusOutgoingMessage.barCodeScanResult.rawValue, "bar_code/scan_result")
        XCTAssertEqual(WebViewExternalBusOutgoingMessage.barCodeScanAborted.rawValue, "bar_code/aborted")
        XCTAssertEqual(WebViewExternalBusOutgoingMessage.improvDiscoveredDevice.rawValue, "improv/discovered_device")
        XCTAssertEqual(
            WebViewExternalBusOutgoingMessage.improvDiscoveredDeviceSetupDone.rawValue,
            "improv/device_setup_done"
        )
        XCTAssertEqual(
            WebViewExternalBusOutgoingMessage.navigate.rawValue,
            "navigate"
        )
        XCTAssertEqual(
            WebViewExternalBusOutgoingMessage.matterCommissionFinish.rawValue,
            "matter/commission/finish"
        )
        XCTAssertEqual(
            WebViewExternalBusOutgoingMessage.kioskModeSet.rawValue,
            "kiosk_mode/set"
        )

        XCTAssertEqual(WebViewExternalBusOutgoingMessage.showNotifications.rawValue, "notifications/show")
        XCTAssertEqual(WebViewExternalBusOutgoingMessage.webRTCStreamStopped.rawValue, "webrtc/stream/stopped")

        XCTAssertEqual(WebViewExternalBusOutgoingMessage.allCases.count, 11)
    }

    @MainActor func testConfigResultIncludesAllExpectedKeys() {
        let result = WebViewExternalBusMessage.configResult

        // Expected keys currently defined in WebViewExternalBusMessage.configResult
        let expectedKeys: Set<String> = [
            "hasSettingsScreen",
            "nativeAudio",
            "hasSidebar",
            "canWriteTag",
            "canCommissionMatter",
            "canShareMatterDeviceToAppleHome",
            "hasMatterStatusReport",
            "canImportThreadCredentials",
            "hasBarCodeScanner",
            "canTransferThreadCredentialsToKeychain",
            "hasAssist",
            "hasAssistSettings",
            "hasCameraPlayer",
            "webrtc",
            "canSetupImprov",
            "downloadFileSupported",
            "hasEntityAddTo",
            "hasSplashscreen",
            "appVersion",
        ]

        let actualKeys = Set(result.keys)
        XCTAssertEqual(actualKeys, expectedKeys)
    }

    @MainActor func testNativeAudioConfigIncludesPreferredPlayerSetting() throws {
        let original = Current.settingsStore.preferNativeAudioPlayer
        let originalRemoteControl = Current.settingsStore.allowHomeAssistantPlaybackControl
        let previousCatalyst = Current.isCatalyst
        defer {
            Current.settingsStore.preferNativeAudioPlayer = original
            Current.settingsStore.allowHomeAssistantPlaybackControl = originalRemoteControl
            Current.isCatalyst = previousCatalyst
        }
        Current.isCatalyst = false
        Current.settingsStore.preferNativeAudioPlayer = true
        Current.settingsStore.allowHomeAssistantPlaybackControl = true

        let nativeAudio = try XCTUnwrap(
            WebViewExternalBusMessage.configResult["nativeAudio"] as? [String: Any]
        )
        XCTAssertEqual(nativeAudio["prefer_native_player"] as? Bool, true)
        XCTAssertEqual(nativeAudio["allow_remote_control"] as? Bool, true)

        Current.settingsStore.preferNativeAudioPlayer = false
        let browserOnly = try XCTUnwrap(
            WebViewExternalBusMessage.configResult["nativeAudio"] as? [String: Any]
        )
        XCTAssertEqual(browserOnly["allow_remote_control"] as? Bool, false)
    }

    @MainActor func testConfigResultReportsWhetherMatterDevicesCanBeSharedToAppleHome() {
        let canShareDevice = Current.matter.canShareDevice
        defer { Current.matter.canShareDevice = canShareDevice }

        Current.matter.canShareDevice = true
        XCTAssertEqual(
            WebViewExternalBusMessage.configResult["canShareMatterDeviceToAppleHome"] as? Bool,
            true
        )

        Current.matter.canShareDevice = false
        XCTAssertEqual(
            WebViewExternalBusMessage.configResult["canShareMatterDeviceToAppleHome"] as? Bool,
            false
        )
    }

    @MainActor func testConfigResultGroupsWebRTCCapabilities() throws {
        let webRTC = try XCTUnwrap(WebViewExternalBusMessage.configResult["webrtc"] as? [String: Any])

        XCTAssertEqual(Set(webRTC.keys), ["hasCameraMicrophoneStream"])
        XCTAssertEqual(webRTC["hasCameraMicrophoneStream"] as? Bool, !Current.isCatalyst)
    }
}
