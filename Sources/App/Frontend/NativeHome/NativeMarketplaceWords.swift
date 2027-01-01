import HADashboardPanelsKit
import HADashboardRuntimeKit
import Shared

/// The words of one server's Marketplace pages: the app's own, in the user's language, and the names the
/// server gives the integrations' categories and the ways they connect, with what it says when it refuses
/// something.
///
/// The names are the server's, in the language it was asked in, so each server has its own. New names make
/// new words, which is how a page that shows the old ones knows to make its list again.
@MainActor
final class NativeMarketplaceWords {
    private var tables: [FrontendTranslationCategory: [String: String]] = [:]
    private var made: (words: DashboardMarketplaceStrings, showsTranslationKeys: Bool)?

    /// The words as the app says them now.
    var current: DashboardMarketplaceStrings {
        words(showingTranslationKeys: prefs.bool(forKey: NativeHomeWords.translationKeysDefault))
    }

    /// The words made the last time, unless the keys were switched on or off or the server gave new names.
    func words(showingTranslationKeys: Bool) -> DashboardMarketplaceStrings {
        if let made, made.showsTranslationKeys == showingTranslationKeys {
            return made.words
        }
        let words = named(DashboardMarketplaceStrings.translated())
        made = (words, showingTranslationKeys)
        return words
    }

    /// Takes the names the server answered with, by what they name. One it did not answer for keeps the names
    /// it had. Whether any of them changed.
    func name(_ answers: [FrontendTranslationCategory: [String: String]]) -> Bool {
        let named = tables.merging(answers) { _, new in new }
        guard named != tables else {
            return false
        }
        tables = named
        made = nil
        return true
    }

    /// One the server has no word for has no name, and is not shown.
    private func named(_ words: DashboardMarketplaceStrings) -> DashboardMarketplaceStrings {
        let categories = tables[.integrationCategory] ?? [:]
        let connectivity = tables[.integrationConnectivity] ?? [:]
        words.integrationCategoryName = { slug in
            let parts = slug.split(separator: ".", maxSplits: 1)
            let path = parts.count > 1 ? "\(parts[0]).subcategory.\(parts[1])" : slug
            return categories["component.homeassistant.integration_category.\(path).name"]
        }
        words.connectivityName = { slug in
            connectivity["component.homeassistant.integration_connectivity.\(slug).name"]
        }
        let refusals = tables[.exceptions] ?? [:]
        words.translatedError = { key, placeholders in
            refusals[key].map { DataEntryFlowWords.fill($0, with: placeholders) }
        }
        return words
    }
}
