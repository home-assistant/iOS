import CoreGraphics
import Foundation

// Must be @objc so we get the same reference in memory, since we're not directly loading the bundle
@objc(MacBridge) public protocol MacBridge: NSObjectProtocol {
    init()

    var deviceName: String { get }

    var distributedNotificationCenter: NotificationCenter { get }
    var workspaceNotificationCenter: NotificationCenter { get }

    var networkConnectivity: MacBridgeNetworkConnectivity { get }
    var networkConnectivityDidChangeNotification: Notification.Name { get }

    var terminationWillBeginNotification: Notification.Name { get }

    var screens: [MacBridgeScreen] { get }
    var screensWillChangeNotification: Notification.Name { get }

    /// Whether at least part of one of the app's windows is on screen, which a fully covered one is not.
    var hasVisibleWindow: Bool { get }
    /// Posted to the default notification center when a window starts or stops being on screen.
    var windowVisibilityDidChangeNotification: Notification.Name { get }

    var frontmostApplication: MacBridgeRunningApplication? { get }
    var frontmostApplicationDidChangeNotification: Notification.Name { get }

    var activationPolicy: MacBridgeActivationPolicy { get set }
    func configureStatusItem(using configuration: MacBridgeStatusItemConfiguration)
    func configureStatusItem(title: String)

    /// Brings app to the foreground
    func activateApp()

    /// Registers a handler invoked when the app is reopened with no visible windows (e.g. the user
    /// clicks the Dock icon). Return `true` from the handler if it fully handled the reopen, which
    /// suppresses AppKit's default window creation.
    func setReopenHandler(_ handler: @escaping () -> Bool)

    func setLoginItem(forBundleIdentifier: String, enabled: Bool) -> Bool
    func isLoginItemEnabled(forBundleIdentifier identifier: String) -> Bool

    /// Relaunches the app after macOS replaces its bundle (TestFlight or App Store background update),
    /// restoring whether a window was visible. Returns `false` when the watcher could not be started.
    func startUpdateRelauncher() -> Bool

    /// Installs a local in-process key-down monitor (no Accessibility permission required) and returns
    /// an opaque token to remove with `removeEventMonitor(_:)`.
    func addLocalKeyDownMonitor(_ handler: @escaping () -> Void) -> AnyObject?
    func removeEventMonitor(_ monitor: AnyObject)
}

@objc(MacBridgeStatusItemCallbackInfo) public protocol MacBridgeStatusItemCallbackInfo {
    var isActive: Bool { get }
    var hasWindows: Bool { get }
    func activate()
    func deactivate()
    func terminate()
}

// not actually possible to represent, via swift into objc and back into swift, the OptionSet import of this
@objc(MacBridgeStatusModifierMask) public enum MacBridgeStatusModifierMask: Int {
    case capsLock = 0b1 // Set if Caps Lock key is pressed.
    case shift = 0b10 // Set if Shift key is pressed.
    case control = 0b100 // Set if Control key is pressed.
    case option = 0b1000 // Set if Option or Alternate key is pressed.
    case command = 0b10000 // Set if Command key is pressed.
    case numericPad = 0b100000 // Set if any key in the numeric keypad is pressed.
    case help = 0b1000000 // Set if the Help key is pressed.
    case function = 0b1000_0000 // Set if any function key is pressed.
}

@objc(MacBridgeStatusItemActionInfo) public protocol MacBridgeStatusItemMenuItem {
    var name: String { get }
    var image: CGImage? { get }
    var imageSize: CGSize { get }
    var isSeparator: Bool { get }
    var keyEquivalentModifierMask: Int { get }
    var keyEquivalent: String { get }
    var subitems: [MacBridgeStatusItemMenuItem] { get }
    var primaryActionHandler: (MacBridgeStatusItemCallbackInfo) -> Void { get }
}

@objc(MacBridgeStatusItemConfiguration) public protocol MacBridgeStatusItemConfiguration {
    var isVisible: Bool { get }
    /// Loaded by AppKit from the asset catalog so the vector template image reaches the menu bar unrasterized.
    var imageName: String { get }
    var imageBundle: Bundle { get }
    var accessibilityLabel: String { get }
    var items: [MacBridgeStatusItemMenuItem] { get }
    var primaryActionHandler: (MacBridgeStatusItemCallbackInfo) -> Void { get }
}

@objc(MacBridgeActivationPolicy) public enum MacBridgeActivationPolicy: Int {
    case regular
    case accessory
    case prohibited
}

@objc(MacBridgeNetworkType) public enum MacBridgeNetworkType: Int {
    case ethernet
    case wifi
    case noNetwork
    case unknown
}

@objc(MacBridgeNetworkConnectivity) public protocol MacBridgeNetworkConnectivity: NSObjectProtocol {
    var networkType: MacBridgeNetworkType { get }
    var hasWiFi: Bool { get }
    var wifi: MacBridgeWiFi? { get }
    var interface: MacBridgeNetworkInterface? { get }
}

@objc(MacBridgeNetworkInterface) public protocol MacBridgeNetworkInterface: NSObjectProtocol {
    var name: String { get }
    var hardwareAddress: String { get }
}

@objc(MacBridgeWiFiConnectivity) public protocol MacBridgeWiFi: NSObjectProtocol {
    var ssid: String { get }
    var bssid: String { get }
}

@objc(MacBridgeScreen) public protocol MacBridgeScreen: NSObjectProtocol {
    var identifier: String { get }
    var name: String { get }
}

@objc(MacBridgeRunningApplication) public protocol MacBridgeRunningApplication: NSObjectProtocol {
    var localizedName: String? { get }
    var bundleIdentifier: String? { get }
    var launchDate: Date? { get }
    var isHidden: Bool { get }
    var ownsMenuBar: Bool { get }
}
