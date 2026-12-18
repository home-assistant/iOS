import Foundation
import Shared

/// External Bus message types used by the web view integration.
/// - See: Home Assistant External Bus docs: https://contributors.home-assistant.io/frontend/reference/external-bus/
/// - See: Frontend implementation:
/// https://github.com/home-assistant/frontend/blob/dev/src/external_app/external_messaging.ts
enum WebViewExternalBusMessage: String, CaseIterable {
    case configGet = "config/get"
    case configScreenShow = "config_screen/show"
    case haptic
    case connectionStatus = "connection-status"
    case frontendLoaded = "frontend/loaded"
    case tagRead = "tag/read"
    case tagWrite = "tag/write"
    case themeUpdate = "theme-update"
    case matterCommission = "matter/commission"
    case matterShareDevice = "matter/share_device"
    case threadImportCredentials = "thread/import_credentials"
    case threadStoreCredentialInAppleKeychain = "thread/store_in_platform_keychain"
    case barCodeScanner = "bar_code/scan"
    case barCodeScannerClose = "bar_code/close"
    case barCodeScannerNotify = "bar_code/notify"
    case assistShow = "assist/show"
    case assistSettings = "assist/settings"
    case scanForImprov = "improv/scan"
    case improvConfigureDevice = "improv/configure_device"
    case focusElement = "focus_element"
    case toastShow = "toast/show"
    case toastHide = "toast/hide"
    case entityAddToGetActions = "entity/add_to/get_actions"
    case entityAddTo = "entity/add_to"
    case cameraPlayerShow = "camera/show"
    case webRTCStreamStart = "webrtc/stream/start"
    case webRTCStreamStop = "webrtc/stream/stop"
    case frontendReloadAndClearCache = "frontend/reload_and_clear_cache"
    case sidebarShow = "sidebar/show"
    case moreInfoOpened = "more_info/opened"
    case moreInfoClosed = "more_info/closed"
    case entityControlled = "entity/controlled"

    @MainActor static var configResult: [String: Any] {
        [
            "hasSettingsScreen": !Current.isCatalyst,
            "nativeAudio": Current.isCatalyst ? [:] : [
                "version": 1,
                "queue": true,
                "remote_control": true,
                "prefer_native_player": Current.settingsStore.preferNativeAudioPlayer,
                "allow_remote_control": Current.settingsStore.preferNativeAudioPlayer
                    && Current.settingsStore.allowHomeAssistantPlaybackControl,
            ],
            "hasSidebar": AppLabsFeature.iosNativeTabBar.isEnabled,
            "canWriteTag": Current.tags.isNFCAvailable,
            "canCommissionMatter": Current.matter.isAvailable,
            "canShareMatterDeviceToAppleHome": Current.matter.canShareDevice,
            "hasMatterStatusReport": Current.matter.isAvailable,
            "canImportThreadCredentials": Current.matter.threadCredentialsSharingEnabled,
            "hasBarCodeScanner": true,
            "canTransferThreadCredentialsToKeychain": Current.matter
                .threadCredentialsStoreInKeychainEnabled,
            "hasAssist": true,
            "hasAssistSettings": true,
            "hasCameraPlayer": !Current.isCatalyst,
            "webrtc": [
                "hasCameraMicrophoneStream": !Current.isCatalyst,
            ],
            "canSetupImprov": true,
            "downloadFileSupported": true,
            "hasEntityAddTo": true,
            "hasSplashscreen": true,
            "appVersion": "\(AppConstants.version) (\(AppConstants.build))",
        ]
    }
}

enum WebViewExternalBusOutgoingMessage: String, CaseIterable {
    case showSidebar = "sidebar/show"
    case showAutomationEditor = "automation/editor/show"
    case barCodeScanResult = "bar_code/scan_result"
    case barCodeScanAborted = "bar_code/aborted"
    case improvDiscoveredDevice = "improv/discovered_device"
    case improvDiscoveredDeviceSetupDone = "improv/device_setup_done"
    case navigate = "navigate"
    case matterCommissionFinish = "matter/commission/finish"
    case kioskModeSet = "kiosk_mode/set"
    case showNotifications = "notifications/show"
    case webRTCStreamStopped = "webrtc/stream/stopped"
}
