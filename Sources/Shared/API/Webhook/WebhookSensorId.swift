import Foundation

public enum WebhookSensorId: String, CaseIterable {
    case iPhoneAudioOutput = "iphone-audio-output"
    case activity = "activity"
    case connectivitySSID = "connectivity_ssid"
    case connectivityBSID = "connectivity_bssid"
    case connectivityConnectionType = "connectivity_connection_type"
    case geocodedLocation = "geocoded_location"
    case lastUpdateTrigger = "last_update_trigger"
    case storage = "storage"
    case camera = "camera"
    case microphone = "microphone"
    case audioOutput = "audio_output"
    case active = "active"
    case displaysCount = "displays_count"
    case primaryDisplayName = "primary_display_name"
    case primaryDisplayId = "primary_display_id"
    case frontmostApp = "frontmost_app"
    /// No longer produced: the watch reports its battery itself, as a device of its own. Kept so the
    /// frozen legacy-era set (`SensorRegistry.legacyEraSensorIDs`) still names IDs the app knows.
    case watchBattery = "watch-battery"
    case watchBatteryState = "watch-battery-state"
    case appVersion = "app-version"
    case locationPermission = "location-permission"
    case focus
    case focusName = "focus_name"
    case pressure
    case kioskMode
    case kioskBrightness
    case kioskVolume
    case kioskScreensaver
    case cameraMotion
    case cameraStream
    case hingeAngle = "hinge_angle"
    case hingeStatus = "hinge_status"
    case devicePose = "device_pose"
    case thermalState = "thermal_state"
    case phoneCall = "phone_call"
    case lowDataMode = "low_data_mode"
    case expensiveNetwork = "expensive_network"
    case vpn
    case localIPAddress = "local_ip_address"
    case timeZone = "time_zone"
    case locale
    case appearance
    case screenOrientation = "screen_orientation"
    case carPlay = "carplay"
    case audioOutputDevice = "audio_output_device"
    case appleWatch = "apple_watch"
    case deviceLocked = "device_locked"
    case nowPlaying = "now_playing"
    case nextCalendarEvent = "next_calendar_event"
}
