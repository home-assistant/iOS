import Combine
import Foundation

/// The choices the Native Home experiment leaves to whoever is trying it: alternatives for parts
/// of the native dashboards that are still being decided. Kept on this device.
final class NativeHomeConfiguration: ObservableObject {
    static let shared = NativeHomeConfiguration()

    private enum Key {
        static let viewPickerStyle = "nativeHome.viewPickerStyle"
        static let disconnectedStyle = "nativeHome.disconnectedStyle"
        static let automationEditorStyle = "nativeHome.automationEditorStyle"
    }

    private let defaults: UserDefaults

    /// Where a dashboard with several views lets the user go between them.
    @Published var viewPickerStyle: NativeHomeViewPickerStyle {
        didSet {
            defaults.set(viewPickerStyle.rawValue, forKey: Key.viewPickerStyle)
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
    }
}
