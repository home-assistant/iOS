@testable import HomeAssistant
import Shared
import Testing

struct SettingsSearchIndexTests {
    @Test("Every settings entry belongs to exactly one objective group")
    func sectionsCoverAllItems() {
        let grouped = SettingsSection.allCases.flatMap(\.allItems)
        // Servers, What's New and the transfer to the new app are rendered outside the objective groups.
        let expected = SettingsItem.allCases.filter { ![.servers, .whatsNew, .transferToNewApp].contains($0) }
        #expect(Set(grouped).count == grouped.count)
        #expect(Set(grouped) == Set(expected))
    }

    @Test("Every indexed entry has search keywords")
    func allItemsHaveKeywords() {
        for item in SettingsItem.allCases where ![.whatsNew, .transferToNewApp].contains(item) {
            #expect(!item.searchKeywords.isEmpty, "\(item.rawValue) has no search keywords")
        }
    }

    @Test("Entries match their own title")
    func matchesTitle() {
        for item in SettingsItem.allCases {
            #expect(item.matches(searchQuery: item.title))
        }
    }

    @Test("Entries match localized keywords, not unrelated queries")
    func matchesKeywords() {
        #expect(SettingsItem.location.matches(searchQuery: "gps"))
        #expect(SettingsItem.notifications.matches(searchQuery: "push"))
        #expect(!SettingsItem.location.matches(searchQuery: "watch face"))
    }

    /// The complications have no row of their own: the watch's page, which holds them, is what a
    /// search for them has to find.
    @Test("Searching for complications finds the Apple Watch")
    func complicationsAreFoundUnderTheAppleWatch() {
        let title = L10n.Settings.DetailsSection.WatchRowComplications.title
        #expect(SettingsItem.watch.contentMatchesSubtitle(searchQuery: title)?.contains(title) == true)
        #expect(SettingsItem.watch.matches(searchQuery: "watch face"))
        // The native home's search only looks at the keywords.
        #expect(SettingsItem.watch.searchKeywords.contains(title))
    }

    /// The name of the protocol Home Assistant speaks to the voice tools server must surface its
    /// row, and so must the screens nested inside it.
    @Test("The voice tools server is found by its protocol and its nested screens")
    func voiceToolsServerIsFoundByItsProtocolAndScreens() {
        #expect(SettingsItem.voiceToolsServer.matches(searchQuery: "wyoming"))
        #expect(SettingsItem.voiceToolsServer.matches(searchQuery: L10n.Settings.VoiceToolsServer.Voices.title))
        #expect(!SettingsItem.appLabs.matches(searchQuery: "wyoming"))
    }

    @Test("Matching is case insensitive")
    func matchingIsCaseInsensitive() {
        #expect(SettingsItem.location.matches(searchQuery: "GPS"))
    }

    @Test("Blank queries match everything")
    func emptyQueryMatches() {
        #expect(SettingsItem.general.matches(searchQuery: "  "))
    }

    @Test("Every screen-backed entry provides content search entries")
    func allScreensProvideContentEntries() {
        // Help is an external link, What's New and the transfer are modals, so they have no screen content.
        for item in SettingsItem.allCases where ![.help, .whatsNew, .transferToNewApp].contains(item) {
            // Live Activities entries are only available alongside their screen.
            if item == .liveActivities, #unavailable(iOS 17.2) { continue }
            #expect(!item.contentSearchEntries.isEmpty, "\(item.rawValue) has no content search entries")
        }
    }

    @Test("Screen content matches produce a subtitle")
    func contentMatchesProduceSubtitle() {
        // "Page zoom" is a row inside the General screen.
        let subtitle = SettingsItem.general.contentMatchesSubtitle(searchQuery: "zoom")
        #expect(subtitle?.localizedStandardContains("zoom") == true)
        #expect(SettingsItem.general.matches(searchQuery: "zoom"))
    }

    @Test("Queries matching only the item title produce no subtitle")
    func titleOnlyMatchHasNoSubtitle() {
        #expect(SettingsItem.privacy.contentMatchesSubtitle(searchQuery: "privacy") == nil)
        #expect(SettingsItem.privacy.matches(searchQuery: "privacy"))
    }

    @Test("Subtitle lists at most three matched rows")
    func subtitleCapsMatchedRows() {
        for item in SettingsItem.allCases {
            if let subtitle = item.contentMatchesSubtitle(searchQuery: "e") {
                #expect(subtitle.components(separatedBy: ", ").count <= 3)
            }
        }
    }
}
