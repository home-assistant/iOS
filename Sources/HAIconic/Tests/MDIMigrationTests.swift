@testable import HAIconic
import Testing

/// Icon names written for an older Material Design Icons, moved to the names the bundled font uses.
///
/// The app looks every name up after `String.normalizingIconString` (in Shared) has dropped the
/// `mdi:` prefix and turned hyphens into underscores, and passes what `migrate(icon:)` returns
/// straight to `MaterialDesignIcons(named:)`. So an entry only works when its key is spelled with
/// underscores and its new name is one the font has.
///
/// The `known…` sets are entries that break those rules today. They are listed here rather than
/// fixed because fixing them changes which icon the app draws; each test fails as soon as one more
/// entry breaks a rule, and as soon as one of these is fixed, so the list has to be updated with
/// the fix.
struct MDIMigrationTests {
    /// Added for version 7 of the icons with the frontend's hyphens. The app never asks for a name
    /// with a hyphen, so the keys are never found, and the new names are not the font's.
    private static let knownHyphenatedKeys: Set<String> = [
        "android-messages", "book-variant-multiple", "desktop-mac", "desktop-mac-dashboard", "diving-scuba",
        "email-receive", "email-receive-outline", "email-send", "email-send-outline",
        "format-textdirection-l-to-r", "format-textdirection-r-to-l", "globe-light", "google-controller",
        "google-controller-off", "receipt-outline", "tablet-android", "text-to-speech", "text-to-speech-off",
        "timeline-help", "timeline-help-outline", "vector-point",
        // Removed rather than renamed.
        "google-home",
    ]

    /// Renamed to a name a later version of the icons removed or renamed again, so the icon falls
    /// back instead of moving. `mosque`, `receipt` and `silo` move to a hyphenated name.
    private static let knownRenamedToAMissingIcon: Set<String> = [
        "airplay", "coin", "coin_outline", "edge_legacy", "hackernews", "xamarian_outline", "yammer",
        "mosque", "receipt", "silo",
    ]

    /// Names the font has (an icon a later version brought back, or never removed) that are still
    /// moved to another icon, or to the sad face, so the app draws something other than the web
    /// frontend for them.
    private static let knownIconsMigratedAway: Set<String> = [
        "account_badge", "account_badge_outline", "application", "application_cog", "application_settings",
        "boom_gate_up", "boom_gate_up_outline", "bowl", "database_refresh", "mosque", "pocket", "pot",
        "receipt", "scooter", "shield_refresh", "shield_refresh_outline", "silo", "sort_alphabetical_ascending",
        "sort_alphabetical_descending", "star_half", "storefront", "timer", "timer_off",
    ]

    private static let iconNames = Set(MaterialDesignIcons.allCases.map(\.name))

    private static func fontHasIcon(named name: String) -> Bool {
        iconNames.contains(name)
    }

    @Test(arguments: [
        ("account_card_details", "card_account_details"),
        ("file_document_box", "text_box"),
        ("chart_snakey", "chart_sankey"),
        ("google_adwords", "google_ads"),
    ])
    func aRenamedIconBecomesItsNewName(old: String, new: String) {
        #expect(MDIMigration.migrate(icon: old) == new)
        #expect(Self.fontHasIcon(named: new))
    }

    @Test(arguments: ["adobe", "amazon", "discord", "twitter_box", "telegram"])
    func aRemovedIconBecomesTheSadFace(name: String) {
        #expect(MDIMigration.migrate(icon: name) == "emoticon_sad")
        #expect(MaterialDesignIcons(named: MDIMigration.migrate(icon: name)) == .emoticonSadIcon)
    }

    @Test(arguments: ["lightbulb", "thermometer", "not_an_icon", "", "mdi:lightbulb"])
    func aNameTheTableDoesNotKnowIsLeftAlone(name: String) {
        #expect(MDIMigration.migrate(icon: name) == name)
    }

    /// `google_adwords` is in both tables; the rename is looked at first.
    @Test func aRenameWinsOverARemoval() {
        #expect(MDIMigration.renamed.keys.filter(MDIMigration.removed.contains) == ["google_adwords"])
        #expect(MDIMigration.migrate(icon: "google_adwords") == "google_ads")
    }

    @Test func everyEntryIsSpelledTheWayTheAppLooksItUp() {
        let keys = Set(MDIMigration.renamed.keys).union(MDIMigration.removed)
        let hyphenated = keys.filter { $0.contains("-") }
        #expect(hyphenated == Self.knownHyphenatedKeys)
    }

    @Test func everyRenamedIconMovesToAnIconTheFontHas() {
        let missing = MDIMigration.renamed
            .filter { !$0.key.contains("-") && !Self.fontHasIcon(named: $0.value) }
            .map(\.key)
        #expect(Set(missing) == Self.knownRenamedToAMissingIcon)
    }

    @Test func noIconTheFontHasIsMigratedAway() {
        let migrated = MaterialDesignIcons.allCases.map(\.name).filter { MDIMigration.migrate(icon: $0) != $0 }
        #expect(Set(migrated) == Self.knownIconsMigratedAway)
    }

    /// Every entry of the frontend's lists is kept, so an edit that drops some shows up here.
    @Test func theTablesKeepEveryEntry() {
        #expect(MDIMigration.renamed.count == 215)
        #expect(MDIMigration.removed.count == 94)
    }

    /// The version of the icons the table goes up to, worked out from how many icons the font has.
    @Test func theMigrationNumberFollowsTheIconCount() {
        #expect(MDIMigration.migrationNumber == MaterialDesignIcons.count / 1000 - 5)
        #expect(MDIMigration.migrationNumber == 2)
    }
}
