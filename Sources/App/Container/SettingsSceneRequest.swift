import Combine
import Foundation

/// The screen of the settings asked for from another window, on Catalyst, where Settings is a
/// window of its own: its presenter is not the one the request was made to, so the request waits
/// here for the Settings window to show it and clear it.
final class SettingsSceneRequest: ObservableObject {
    static let shared = SettingsSceneRequest()

    @Published var item: SettingsItem?
}
