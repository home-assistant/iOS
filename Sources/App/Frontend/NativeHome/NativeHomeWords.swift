import HADashboardPanelsKit
import Shared

/// The words of the pages the native home draws, in the user's language, made once and handed to
/// every view that reads them.
///
/// Each set is made of hundreds of translations (well over two thousand between them), and most
/// are held by reference: made afresh each time a view is drawn, they cost the main thread tens of
/// milliseconds a time and told every view reading them that its words had changed. The language
/// is the system's for the app, which restarts the app when it changes, so one set lasts the
/// process. The debug menu's switch that shows the translations' keys in place of their text is
/// the one thing that changes them while the app runs: they are made again when it is flipped.
@MainActor
final class NativeHomeWords {
    let panel: DashboardPanelStrings

    /// Whether these were made while the translations' keys were shown in place of their text.
    let showsTranslationKeys: Bool

    /// The default that says the translations' keys are shown, which the debug menu flips.
    static let translationKeysDefault = "showTranslationKeys"

    private static var made: NativeHomeWords?

    private init(showsTranslationKeys: Bool) {
        self.showsTranslationKeys = showsTranslationKeys
        self.panel = .app
    }

    /// The words as the app says them now.
    static var current: NativeHomeWords {
        words(showingTranslationKeys: prefs.bool(forKey: translationKeysDefault))
    }

    /// The words made the last time, unless the keys have been switched on or off since.
    static func words(showingTranslationKeys: Bool) -> NativeHomeWords {
        if let made, made.showsTranslationKeys == showingTranslationKeys {
            return made
        }
        let words = NativeHomeWords(showsTranslationKeys: showingTranslationKeys)
        made = words
        return words
    }
}
