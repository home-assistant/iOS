@testable import Shared
import Testing

struct WebhookSensorIdTests {
    @Test func testWebhookSensorIdRawValues() async throws {
        assert(WebhookSensorId.iPhoneAudioOutput.rawValue == "iphone-audio-output")
        assert(WebhookSensorId.activity.rawValue == "activity")
        assert(WebhookSensorId.connectivitySSID.rawValue == "connectivity_ssid")
        assert(WebhookSensorId.connectivityBSID.rawValue == "connectivity_bssid")
        assert(WebhookSensorId.connectivityIPAddress.rawValue == "connectivity_ip_address")
        assert(WebhookSensorId.connectivityConnectionType.rawValue == "connectivity_connection_type")
        assert(WebhookSensorId.geocodedLocation.rawValue == "geocoded_location")
        assert(WebhookSensorId.lastUpdateTrigger.rawValue == "last_update_trigger")
        assert(WebhookSensorId.storage.rawValue == "storage")
        assert(WebhookSensorId.camera.rawValue == "camera")
        assert(WebhookSensorId.microphone.rawValue == "microphone")
        assert(WebhookSensorId.audioOutput.rawValue == "audio_output")
        assert(WebhookSensorId.active.rawValue == "active")
        assert(WebhookSensorId.displaysCount.rawValue == "displays_count")
        assert(WebhookSensorId.primaryDisplayName.rawValue == "primary_display_name")
        assert(WebhookSensorId.primaryDisplayId.rawValue == "primary_display_id")
        assert(WebhookSensorId.frontmostApp.rawValue == "frontmost_app")
        assert(WebhookSensorId.watchBattery.rawValue == "watch-battery")
        assert(WebhookSensorId.watchBatteryState.rawValue == "watch-battery-state")
        assert(WebhookSensorId.appVersion.rawValue == "app-version")
        assert(WebhookSensorId.locationPermission.rawValue == "location-permission")
        assert(WebhookSensorId.focus.rawValue == "focus")
        assert(WebhookSensorId.focusName.rawValue == "focus_name")
        assert(WebhookSensorId.pressure.rawValue == "pressure")
        assert(WebhookSensorId.kioskMode.rawValue == "kioskMode")
        assert(WebhookSensorId.kioskBrightness.rawValue == "kioskBrightness")
        assert(WebhookSensorId.kioskVolume.rawValue == "kioskVolume")
        assert(WebhookSensorId.kioskScreensaver.rawValue == "kioskScreensaver")
        assert(WebhookSensorId.cameraMotion.rawValue == "cameraMotion")
        assert(WebhookSensorId.cameraStream.rawValue == "cameraStream")
        assert(WebhookSensorId.hingeAngle.rawValue == "hinge_angle")
        assert(WebhookSensorId.hingeStatus.rawValue == "hinge_status")
        assert(WebhookSensorId.devicePose.rawValue == "device_pose")
        assert(
            WebhookSensorId.allCases.count == 33,
            "WebhookSensorId has different number of cases than defined in test, \(WebhookSensorId.allCases.count)"
        )
    }
}
