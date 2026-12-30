import Foundation

/// What stands in a log for a value that was taken out of it, named after what the value was so the
/// line still tells what happened.
public enum LogRedactionPlaceholder: String, CaseIterable {
    case redacted = "<redacted>"
    case externalURL = "<external URL>"
    case remoteUIURL = "<remote UI URL>"
    case internalURL = "<internal URL>"
    /// The address of a server the app does not hold yet, as it is during onboarding.
    case serverURL = "<server URL>"
    case coordinates = "<coordinates>"
    case latitude = "<latitude>"
    case longitude = "<longitude>"
    case address = "<address>"
    case ssid = "<SSID>"
    case bssid = "<BSSID>"
    case hardwareAddress = "<hardware address>"
    case ipAddress = "<IP address>"
    case deviceName = "<device name>"
    case appName = "<app name>"
    case focusName = "<Focus name>"
    case healthData = "<health data>"
    case notificationText = "<notification text>"
    case replyText = "<reply text>"
    case assistRequest = "<Assist request>"
    case assistResponse = "<Assist response>"
    case audioURL = "<audio URL>"
    case barcode = "<barcode>"
    case serialNumber = "<serial number>"
    case calendarEvent = "<calendar event>"
    case reminder = "<reminder>"
}
