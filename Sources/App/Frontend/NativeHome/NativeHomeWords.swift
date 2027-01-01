import HADashboardPanelsKit
import HADashboardRuntimeKit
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
    let registries: RegistriesStrings
    let systemPages: DashboardSystemPagesStrings
    let dashboards: DashboardsStrings
    let automations: AutomationsStrings
    let voice: DashboardVoiceStrings
    let apps: DashboardAppsStrings
    let marketplace: DashboardMarketplaceStrings
    let homeEditing: HomeEditingStrings
    let dashboardEditor: DashboardEditorStrings

    /// Whether these were made while the translations' keys were shown in place of their text.
    let showsTranslationKeys: Bool

    /// The default that says the translations' keys are shown, which the debug menu flips.
    static let translationKeysDefault = "showTranslationKeys"

    private static var made: NativeHomeWords?

    /// What the server calls the device classes, once its translations are read: the app has no
    /// words of its own for them.
    private static var deviceClassName: (@Sendable (_ domain: String, _ deviceClass: String) -> String)?

    /// The server's translations of the integrations' categories and the ways they connect, once a page of the
    /// Marketplace read them.
    private static var marketplaceTranslations: [String: String] = [:]

    private init(showsTranslationKeys: Bool) {
        self.showsTranslationKeys = showsTranslationKeys
        self.panel = .app
        self.registries = .app
        self.systemPages = .app
        self.dashboards = .app
        self.automations = .app
        self.voice = .app
        self.apps = .app
        self.marketplace = DashboardMarketplaceStrings.translated()
        self.homeEditing = .app(colorName: registries.colorName)
        self.dashboardEditor = .app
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
        if let deviceClassName {
            words.registries.entities.deviceClassName = deviceClassName
        }
        words.nameMarketplaceFilters()
        made = words
        return words
    }

    /// Names the device classes as the server does, in the user's language, and in English those
    /// it has no word for.
    static func nameDeviceClasses(in translations: [String: String]) {
        guard !translations.isEmpty else { return }
        let name: @Sendable (String, String) -> String = { domain, deviceClass in
            translations["component.\(domain).entity_component.\(deviceClass).name"]
                ?? RegistriesEntityStrings.englishDeviceClassName(domain: domain, deviceClass: deviceClass)
        }
        deviceClassName = name
        made?.registries.entities.deviceClassName = name
    }

    /// Names the integrations' categories and the ways they connect as the server does, in the user's language.
    /// One it has no word for has no name, and is not shown.
    static func nameMarketplaceFilters(in translations: [String: String]) {
        guard !translations.isEmpty else { return }
        marketplaceTranslations = translations
        made?.nameMarketplaceFilters()
    }

    private func nameMarketplaceFilters() {
        let translations = Self.marketplaceTranslations
        marketplace.integrationCategoryName = { slug in
            let parts = slug.split(separator: ".", maxSplits: 1)
            let path = parts.count > 1 ? "\(parts[0]).subcategory.\(parts[1])" : slug
            return translations["component.homeassistant.integration_category.\(path).name"]
        }
        marketplace.connectivityName = { slug in
            translations["component.homeassistant.integration_connectivity.\(slug).name"]
        }
    }
}
