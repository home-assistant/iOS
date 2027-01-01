import Combine
import Foundation
import HADesignSystemKit

/// The choices the Native Home experiment leaves to whoever is trying it: alternatives for parts
/// of the native dashboards that are still being decided. Kept on this device.
final class NativeHomeConfiguration: ObservableObject {
    static let shared = NativeHomeConfiguration()

    private enum Key {
        static let viewPickerStyle = "nativeHome.viewPickerStyle"
        static let disconnectedStyle = "nativeHome.disconnectedStyle"
        static let automationEditorStyle = "nativeHome.automationEditorStyle"
        static let usesPlatformComponents = "nativeHome.usesPlatformComponents"
        static let swipesBetweenViews = "nativeHome.swipesBetweenViews"
    }

    private let defaults: UserDefaults

    /// Where a dashboard with several views lets the user go between them.
    @Published var viewPickerStyle: NativeHomeViewPickerStyle {
        didSet {
            defaults.set(viewPickerStyle.rawValue, forKey: Key.viewPickerStyle)
        }
    }

    /// Whether a swipe across a dashboard goes to the view beside the one on screen.
    @Published var swipesBetweenViews: Bool {
        didSet {
            defaults.set(swipesBetweenViews, forKey: Key.swipesBetweenViews)
        }
    }

    /// Where the pages say the server is out of reach.
    @Published var disconnectedStyle: NativeHomeDisconnectedStyle {
        didSet {
            defaults.set(disconnectedStyle.rawValue, forKey: Key.disconnectedStyle)
        }
    }

    /// How the native editor of an automation looks.
    @Published var automationEditorStyle: NativeHomeAutomationEditorStyle {
        didSet {
            defaults.set(automationEditorStyle.rawValue, forKey: Key.automationEditorStyle)
        }
    }

    /// Whether text fields, menus, sliders and switches are the system's instead of the frontend's.
    @Published var usesPlatformComponents: Bool {
        didSet {
            defaults.set(usesPlatformComponents, forKey: Key.usesPlatformComponents)
        }
    }

    /// The look the components of the native pages are drawn in.
    var componentStyle: HAComponentStyle {
        usesPlatformComponents ? .platform : .frontend
    }

    /// Whether the configuration is asked for over the dashboard, from the debug menu.
    @Published var isPresented = false

    init(defaults: UserDefaults = .standard) {
        self.defaults = defaults
        // A value this build does not know (one a later build saved) reads as the default.
        self.viewPickerStyle = defaults.string(forKey: Key.viewPickerStyle)
            .flatMap(NativeHomeViewPickerStyle.init(rawValue:)) ?? .titleMenu
        self.disconnectedStyle = defaults.string(forKey: Key.disconnectedStyle)
            .flatMap(NativeHomeDisconnectedStyle.init(rawValue:)) ?? .bottomAccessory
        self.automationEditorStyle = defaults.string(forKey: Key.automationEditorStyle)
            .flatMap(NativeHomeAutomationEditorStyle.init(rawValue:)) ?? .platform
        self.usesPlatformComponents = defaults.bool(forKey: Key.usesPlatformComponents)
        // On until it is switched off.
        self.swipesBetweenViews = defaults.object(forKey: Key.swipesBetweenViews) == nil
            || defaults.bool(forKey: Key.swipesBetweenViews)
    }
}
