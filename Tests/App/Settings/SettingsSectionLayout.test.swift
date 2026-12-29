@testable import HomeAssistant
import Testing

struct SettingsSectionLayoutTests {
    @Test("App Labs is the last section and stands on its own")
    func appLabsIsTheLastStandaloneSection() {
        #expect(SettingsSection.allCases.last == .appLabs)
        #expect(SettingsSection.appLabs.allItems == [.appLabs])
        #expect(!SettingsSection.helpSupport.allItems.contains(.appLabs))
    }

    /// The iOS list renders What's New, Beta Tester Updates and About after the objective groups,
    /// so Alerts and App Labs have to be held back from that batch to end up below them.
    @Test("Alerts and App Labs are held back from the groups rendered above the trailing rows")
    func alertsAndAppLabsAreNotRenderedWithTheOtherGroups() {
        #expect(SettingsSection.groupsAboveServers(hasRecentAlert: false).isEmpty)
        #expect(SettingsSection.groupsBelowTrailingRows(hasRecentAlert: false) == [.alerts, .appLabs])
        #expect(SettingsSection.groupsBelowServers(hasRecentAlert: false) == SettingsSection.allCases)
        let groups = SettingsSection.groupsAboveTrailingRows
        #expect(groups == Array(SettingsSection.allCases.dropLast(2)))
    }

    /// A recent alert moves Alerts to the top of the list, on iOS and in the Mac sidebar alike.
    @Test("A recent alert moves Alerts above the servers")
    func aRecentAlertMovesAlertsToTheTop() {
        #expect(SettingsSection.groupsAboveServers(hasRecentAlert: true) == [.alerts])
        #expect(SettingsSection.groupsBelowTrailingRows(hasRecentAlert: true) == [.appLabs])
        let macGroups = SettingsSection.groupsBelowServers(hasRecentAlert: true)
        #expect(macGroups == SettingsSection.allCases.filter { $0 != .alerts })
    }

    @Test("The Alerts and App Labs sections have no header, since their only row names them")
    func standaloneSectionsHaveNoHeader() {
        #expect(SettingsSection.alerts.header == nil)
        #expect(SettingsSection.alerts.allItems == [.alerts])
        #expect(SettingsSection.appLabs.header == nil)
        for section in SettingsSection.allCases where ![.alerts, .appLabs].contains(section) {
            #expect(section.header?.isEmpty == false, "\(section.rawValue) has no header")
        }
    }

    @Test("The Apple ecosystem lists the watch, CarPlay, the Apple TV and Siri")
    func appleEcosystemListsItsDevicesAndSiri() {
        #expect(SettingsSection.appleEcosystem.allItems == [.watch, .carPlay, .appleTV, .siri])
    }

    /// The device lends Home Assistant its speech recognition and synthesis, so the row sits with
    /// the other things shared from this device rather than in App Labs.
    @Test("The voice tools server is shared from this device")
    func voiceToolsServerIsSharedFromThisDevice() {
        #expect(SettingsSection.shareFromDevice.allItems.last == .voiceToolsServer)
        #expect(!SettingsSection.appLabs.allItems.contains(.voiceToolsServer))
    }

    /// UI tests find the Alerts row by its identifier; the other rows get one of their own.
    @Test("Every entry's row has its own accessibility identifier")
    func everyEntryHasItsOwnAccessibilityIdentifier() {
        #expect(SettingsItem.alerts.accessibilityIdentifier == AccessibilityIdentifier.settingsAlerts.rawValue)
        let identifiers = SettingsItem.allCases.map(\.accessibilityIdentifier)
        #expect(Set(identifiers).count == identifiers.count)
    }

    @Test("App Labs is the only entry carrying a static subtitle")
    func appLabsIsTheOnlyEntryWithASubtitle() {
        #expect(SettingsItem.appLabs.subtitle?.isEmpty == false)
        for item in SettingsItem.allCases where item != .appLabs {
            #expect(item.subtitle == nil, "\(item.rawValue) unexpectedly has a subtitle")
        }
    }
}
