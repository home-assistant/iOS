#if os(macOS)
import Foundation
import Shared

/// The app's translations, read straight from the bundle of `Shared`: `L10n` opens the storage of the app
/// group, which this target has no entitlement for yet.
enum MacStrings {
    static var back: String { string("onboarding.permissions.back") }
    static var reloadPage: String { string("menu.view.reload_page") }
    static var addressTitle: String { string("onboarding.manual_url_entry.title") }
    static var addressPlaceholder: String { string("onboarding.manual_setup.text_field.placeholder") }
    static var connect: String { string("onboarding.manual_url_entry.primary_action.title") }

    private static func string(_ key: String) -> String {
        Bundle(for: HomeAssistantAPI.self).localizedString(forKey: key, value: nil, table: "Localizable")
    }
}
#endif
