import HADashboardPanelsKit
import SwiftUI
import Testing

/// The English the pages say when the host hands in no translations.
struct DashboardPanelStringsTests {
    private let strings = DashboardPanelStrings()

    @Test func everyPlainStringSaysSomethingAndHasNoPlaceholderLeft() {
        let values = Mirror(reflecting: strings).children.compactMap { child in
            (child.value as? String).map { (child.label ?? "", $0) }
        }

        #expect(values.count > 190)
        for (label, value) in values {
            #expect(!value.trimmingCharacters(in: .whitespaces).isEmpty, "\(label) is empty")
            #expect(!value.contains("%@") && !value.contains("%li"), "\(label) has a placeholder: \(value)")
        }
    }

    @Test func aStringWithACountPutsTheCountIn() {
        #expect(strings.calendarRepeatInterval(2) == "Repeat interval: 2")
        #expect(strings.historyShowResults(12) == "Show 12 results")
        #expect(strings.historySourcesCount(3) == "Sources: 3")
        #expect(strings.historyTargetEntitiesCount(1) == "1 entities")
        #expect(strings.mapPeopleCount(4) == "4 people")
    }

    @Test func aStringWithANamePutsTheNameIn() {
        #expect(strings.energyBalanceExported("2 kWh") == "Total energy exported: 2 kWh")
        #expect(strings.energyBalanceImported("3 kWh") == "Total energy imported: 3 kWh")
        #expect(strings.energyBalanceNetExport("1 kWh") == "Net energy exported: 1 kWh")
        #expect(strings.energyBalanceNetImport("1 kWh") == "Net energy imported: 1 kWh")
        #expect(strings.energyGraphNetCost("€ 4.20") == "Net grid cost € 4.20")
        #expect(strings.energyGraphProduction("5 kWh") == "Production 5 kWh")
        #expect(strings.energyGraphTotal("6 kWh") == "Total 6 kWh")
        #expect(strings.energyGraphTotalProduced("7 kWh") == "Total produced 7 kWh")
        #expect(strings.energyPhraseNamedBatteryCharged("Battery") == "Battery charged")
        #expect(strings.energyPhraseNamedBatteryDischarged("Battery") == "Battery discharged")
        #expect(strings.energyPhraseNamedGridConsumed("Grid") == "Grid consumed")
        #expect(strings.energyPhraseNamedGridExported("Grid") == "Grid exported")
        #expect(strings.energyPhraseNamedGridImported("Grid") == "Grid imported")
        #expect(strings.energyPhraseUntracked("Heat pump") == "Heat pump (untracked)")
        #expect(
            strings
                .repairsBreaksInVersion("2027.1") ==
                "This stops working in version 2027.1. Please address before upgrading."
        )
        #expect(strings.repairsIgnoredInVersion("2026.12") == "This issue was ignored in version 2026.12.")
        #expect(strings.repairsIgnoredInVersionShort("2026.12") == "Ignored in version 2026.12")
        #expect(strings.repairsReportedBy("Demo") == "Reported by Demo")
    }

    @Test func theProfilesStringsPutTheirValuesIn() {
        #expect(strings.profileThemeOnlyLight("Day") == "\"Day\" only has a light mode.")
        #expect(strings.profileThemeOnlyDark("Night") == "\"Night\" only has a dark mode.")
        #expect(
            strings.profileThemeFixedColors("Ocean")
                == "\"Ocean\" has fixed colors and doesn't switch between light and dark mode."
        )
        #expect(strings.profileThemeSetsBothColors("Ocean") == "Both colors are set by \"Ocean\".")
        #expect(strings.profileThemeSetsPrimaryColor("Ocean") == "The primary color is set by \"Ocean\".")
        #expect(strings.profileThemeSetsAccentColor("Ocean") == "The accent color is set by \"Ocean\".")
        #expect(strings.profileTimeZoneLocal("Europe/Amsterdam") == "Use your local time zone (Europe/Amsterdam)")
        #expect(strings.profileTimeZoneServer("UTC") == "Use server time zone (UTC)")
        #expect(strings.profileMFAConfirmDisable("Notify") == "Are you sure you want to disable Notify?")
        #expect(strings.profileSessionsCreated("2 days ago") == "Created 2 days ago")
        #expect(strings.profileSessionsExpires("in 3 days") == "Expires in 3 days")
        #expect(strings.profileSessionsLastUsed("3 hours ago", "192.0.2.24") == "Last used 3 hours ago from 192.0.2.24")
        #expect(strings.profileSessionsConfirmDeleteText("iOS app").hasPrefix(
            "The refresh token for 'iOS app' will be permanently deleted."
        ))
        #expect(strings.profileSessionsConfirmDisableExpirationText("iOS app").hasPrefix(
            "The refresh token for 'iOS app' will never expire."
        ))
        #expect(strings.profileAccessTokensCreated("yesterday") == "Created yesterday")
        #expect(strings.profileAccessTokensCreatedTitle("Grafana") == "Token created: Grafana")
        #expect(
            strings.profileAccessTokensConfirmDeleteText("Grafana")
                == "Are you sure you want to delete the long-lived access token for Grafana?"
        )
    }

    @Test func aStringWithTwoValuesPutsThemInInOrder() {
        #expect(strings.energyCompareInfo("June", "May") == "You are comparing the period June with the period May")
        #expect(strings.repairsCreatedAtBy("2 days ago", "Demo") == "2 days ago by Demo")
    }

    @Test func aNameWithAPercentSignIsPutInAsItIs() {
        #expect(strings.energyPhraseUntracked("100% heat") == "100% heat (untracked)")
    }

    @MainActor
    @Test func thePagesReadEnglishUntilTheHostSetsItsOwn() {
        var environment = EnvironmentValues()
        #expect(environment.dashboardPanelStrings.repairsTitle == "Repairs")

        var translated = DashboardPanelStrings()
        translated.repairsTitle = "Reparaties"
        environment.dashboardPanelStrings = translated

        #expect(environment.dashboardPanelStrings.repairsTitle == "Reparaties")
    }
}
