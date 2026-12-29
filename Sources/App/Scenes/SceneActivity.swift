import UIKit

enum SceneActivity: CaseIterable {
    case webView
    case settings
    case kioskSettings
    case about
    case carPlay
    case assist
    case onboarding

    init(activityIdentifier: String) {
        self = Self.allCases.first(where: { $0.activityIdentifier == activityIdentifier }) ?? .webView
    }

    init(configurationName: String) {
        self = Self.allCases.first(where: { $0.configurationName == configurationName }) ?? .webView
    }

    var activity: NSUserActivity {
        let activity = NSUserActivity(activityType: activityIdentifier)
        // `targetContentIdentifier` is what SwiftUI `handlesExternalEvents(matching:)` matches against, so
        // scenes activated for this activity route to the right `WindowGroup` (e.g. Settings) in `HAApp`.
        activity.targetContentIdentifier = activityIdentifier
        return activity
    }

    func activity(with userInfo: [AnyHashable: Any]) -> NSUserActivity {
        let activity = NSUserActivity(activityType: activityIdentifier)
        activity.targetContentIdentifier = activityIdentifier
        activity.userInfo = userInfo
        return activity
    }

    var activityIdentifier: String {
        switch self {
        case .settings: return "ha.settings"
        case .kioskSettings: return "ha.kioskSettings"
        case .webView: return "ha.webview"
        case .about: return "ha.about"
        case .carPlay: return "ha.carPlay"
        case .assist: return "ha.assist"
        case .onboarding: return "ha.onboarding"
        }
    }

    var configurationName: String {
        switch self {
        case .webView: return "WebView"
        case .settings: return "Settings"
        case .kioskSettings: return "KioskSettings"
        case .about: return "About"
        case .carPlay: return "CarPlay"
        case .assist: return "Assist"
        case .onboarding: return "Onboarding"
        }
    }

    var configuration: UISceneConfiguration {
        switch self {
        case .webView, .settings, .kioskSettings, .about, .assist, .onboarding:
            let configuration = UISceneConfiguration(name: configurationName, sessionRole: .windowApplication)
            configuration.delegateClass = sceneDelegateClass
            return configuration
        case .carPlay: return .init(name: configurationName, sessionRole: .carTemplateApplication)
        }
    }

    /// The size a window of this kind opens at before the user has ever placed it. `nil` leaves the window to
    /// macOS, which opens it at the frontmost window's frame.
    var defaultMacWindowSize: CGSize? {
        switch self {
        case .assist: return .init(width: 400, height: 600)
        case .webView, .settings, .kioskSettings, .about, .carPlay, .onboarding: return nil
        }
    }

    /// Windows that remember their geometry need a scene delegate to receive the lifecycle callbacks
    /// `WindowScenesManager` acts on. The main window's delegate is attached in `AppDelegate` instead, since it
    /// also carries quick-action and browser-launch behaviour.
    private var sceneDelegateClass: AnyClass? {
        switch self {
        case .assist: return AssistWindowSceneDelegate.self
        case .webView, .settings, .kioskSettings, .about, .carPlay, .onboarding: return nil
        }
    }
}
