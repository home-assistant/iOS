import HADashboardKit
import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The dashboards' words are the app's translations, the ones that take a value too.
struct DashboardStringsAppTests {
    private let strings = DashboardStrings.app

    @Test func theWordsThatTakeAValueAreTheApps() {
        typealias MoreInfo = L10n.NativeHome.MoreInfo
        #expect(strings.confirmAction("Restart") == L10n.NativeHome.Confirmation.action("Restart"))
        #expect(
            strings.distributionDomainMismatch("light") == L10n.NativeHome.Cards.Distribution
                .domainMismatch("light")
        )
        #expect(
            strings.distributionDeviceClassMismatch("power") == L10n.NativeHome.Cards.Distribution
                .deviceClassMismatch("power")
        )
        #expect(strings.todoList.deleteConfirmText(2) == L10n.NativeHome.Cards.TodoList.deleteConfirmText(2))
        #expect(strings.timerList.pausedName("Tea") == L10n.NativeHome.Cards.TimerList.pausedName("Tea"))
        #expect(strings.timerList.finishedName("Tea") == L10n.NativeHome.Cards.TimerList.finishedName("Tea"))
        #expect(strings.settingsDeleteConfirmation("Lamp") == MoreInfo.Settings.deleteConfirmation("Lamp"))
        #expect(strings.settingsMainEntity("Hub") == MoreInfo.Settings.mainEntity("Hub"))
        #expect(strings.settingsTypeDefault("Switch") == MoreInfo.Settings.typeDefault("Switch"))
        #expect(strings.settingsPrecisionDefault("1.0") == MoreInfo.Settings.precisionDefault("1.0"))
        #expect(strings.settingsDisabledBy("user") == MoreInfo.Settings.disabledBy("user"))
        #expect(strings.logbookByUser("Ann") == L10n.NativeHome.Logbook.byUser("Ann"))
        #expect(strings.logbookVia("Hue") == L10n.NativeHome.Logbook.via("Hue"))
        #expect(strings.cardNotAvailableMessage("map") == L10n.NativeHome.UnsupportedCard.message("map"))
        #expect(strings.featureNotAvailable("fan-speed") == L10n.NativeHome.Unsupported.cardFeature("fan-speed"))
        #expect(strings.scriptRunningParallel(2) == MoreInfo.Script.runningParallel(2))
        #expect(strings.scriptRunningQueued(3) == MoreInfo.Script.runningQueued(3))
        #expect(strings.toggleEntity("Lamp") == MoreInfo.Toggle.toggle("Lamp"))
        #expect(strings.turnEntityOn("Lamp") == MoreInfo.Toggle.turnOn("Lamp"))
        #expect(strings.turnEntityOff("Lamp") == MoreInfo.Toggle.turnOff("Lamp"))
        #expect(strings.coverRequested("50 %") == MoreInfo.Cover.requested("50 %"))
        #expect(strings.coverCurrently("40 %") == MoreInfo.Cover.currently("40 %"))
        #expect(strings.coverSetPosition("30 %") == MoreInfo.Cover.setPosition("30 %"))
        #expect(strings.coverSetTiltPosition("20 %") == MoreInfo.Cover.setTiltPosition("20 %"))
        #expect(strings.lightFavoriteColor(4) == MoreInfo.Light.favoriteColor(4))
        #expect(strings.hvacModeName("heat") == ClimateHvacMode.localizedTitle(forMode: "heat"))
        #expect(strings.timerStartPreset("5 min") == L10n.NativeHome.Feature.Timer.startPreset("5 min"))
        #expect(strings.weatherCardinalDirection(.sw) == L10n.NativeHome.Weather.CardinalDirection.sw)
        #expect(strings.relatedKind(.script) == L10n.NativeHome.MoreInfo.Related.script)
        #expect(strings.summaryText(.lights(on: 0)) == L10n.NativeHome.Status.Lights.allOff)
        #expect(strings.staleState == L10n.Watch.EntityDetails.stale)
        #expect(strings.home == .app)
    }

    /// What the profile says a theme decides on its own names the theme, as the frontend does.
    @Test func theProfileNamesTheThemeThatDecides() {
        let app = DashboardPanelStrings.app
        let kit = DashboardPanelStrings()
        #expect(app.profileThemeFixedColors("Metro") == kit.profileThemeFixedColors("Metro"))
        #expect(app.profileThemeOnlyDark("Metro") == kit.profileThemeOnlyDark("Metro"))
        #expect(app.profileThemeOnlyLight("Metro") == kit.profileThemeOnlyLight("Metro"))
        #expect(app.profileThemeSetsAccentColor("Metro") == kit.profileThemeSetsAccentColor("Metro"))
        #expect(app.profileThemeSetsBothColors("Metro") == kit.profileThemeSetsBothColors("Metro"))
        #expect(app.profileThemeSetsPrimaryColor("Metro") == kit.profileThemeSetsPrimaryColor("Metro"))
        #expect(app.profileUserPreferences == L10n.NativeHome.Profile.appearance)
        #expect(app.profileDashboardHome == L10n.NativeHome.Profile.homeDashboard)
    }

    /// A shortcut without a name of its own is called what the page it leads to is, and the picker
    /// of pages names every group and every page the app adds to the server's.
    @Test func thePagesAShortcutCanLeadToAreNamed() {
        let words = strings.navigation
        #expect(words.panelTitles == DashboardsManagementStrings.app.panelTitles)
        #expect(words.panelTitles["light"] == L10n.NativeHome.Dashboards.Management.PanelTitles.light)
        #expect(Set(words.routeTitles.keys) == Set(NavigationConfigRoute.allCases))
        #expect(words.routeTitles[.devices] == L10n.NativeHome.Config.devicesTitle)
        #expect(words.groupTitles[.otherRoutes] == L10n.NativeHome.Navigation.otherRoutes)
        #expect(words.groupTitles[.views] == L10n.NativeHome.views)
        #expect(words.assist == L10n.NativeHome.Menu.assist)
    }

    @Test func aStatisticTypeIsCalledWhatTheAppCallsIt() {
        typealias StatType = L10n.NativeHome.Cards.Statistics.StatType
        #expect(strings.statisticType(.change) == StatType.change)
        #expect(strings.statisticType(.state) == StatType.state)
        #expect(strings.statisticType(.sum) == StatType.sum)
        #expect(strings.statisticType(.min) == StatType.min)
        #expect(strings.statisticType(.max) == StatType.max)
        #expect(strings.statisticType(.mean) == StatType.mean)
        #expect(strings.statisticType(.unknown) == HADashboardStatisticType.unknown.rawValue)
        #expect(
            Set(HADashboardStatisticType.allCases.map(strings.statisticType)).count
                == HADashboardStatisticType.allCases.count
        )
    }

    @Test func editingAnEntityIsNamedByItsDomain() {
        typealias Edit = L10n.NativeHome.MoreInfo.Edit
        #expect(strings.moreInfoEditEntity("automation") == Edit.automation)
        #expect(strings.moreInfoEditEntity("script") == Edit.script)
        #expect(strings.moreInfoEditEntity("scene") == Edit.scene)
        #expect(strings.moreInfoEditEntity("person") == Edit.person)
        #expect(strings.moreInfoEditEntity("light") == Edit.entity)
        #expect(strings.moreInfoEditEntity("not_a_domain") == Edit.entity)
    }

    @Test func whatAnEntityIsAddedToIsNamed() {
        typealias AddTo = L10n.NativeHome.MoreInfo.AddTo
        #expect(strings.addToElement(.automationTrigger) == AddTo.newTrigger)
        #expect(strings.addToElement(.automationCondition) == AddTo.newCondition)
        #expect(strings.addToElement(.automationAction) == AddTo.newAction)
        #expect(strings.addToElement(.scriptAction) == AddTo.newAction)
    }

    @Test func aThermostatsActionHasTheAppsWordsForIdleAndOff() {
        #expect(
            strings.hvacActionName("idle")
                == CoreStrings.componentClimateEntityComponentStateAttributesHvacActionStateIdle
        )
        #expect(
            strings.hvacActionName("off")
                == CoreStrings.componentClimateEntityComponentStateAttributesHvacActionStateOff
        )
        #expect(strings.hvacActionName("heating") == ClimateControlState.displayName(forMode: "heating"))
    }

    @Test func countsSayNoneOneOrMany() {
        #expect(strings.repairsCount(0) == L10n.NativeHome.Repairs.none)
        #expect(strings.repairsCount(1) == L10n.NativeHome.Repairs.Count.one(1))
        #expect(strings.repairsCount(4) == L10n.NativeHome.Repairs.Count.other(4))
        #expect(strings.updatesCount(0) == L10n.NativeHome.Updates.none)
        #expect(strings.updatesCount(1) == L10n.NativeHome.Updates.Count.one(1))
        #expect(strings.updatesCount(3) == L10n.NativeHome.Updates.Count.other(3))
        #expect(strings.discoveredDevicesCount(0) == L10n.NativeHome.DiscoveredDevices.none)
        #expect(strings.discoveredDevicesCount(1) == L10n.NativeHome.DiscoveredDevices.Count.one(1))
        #expect(strings.discoveredDevicesCount(2) == L10n.NativeHome.DiscoveredDevices.Count.other(2))
    }

    @Test func anAreaControlSaysWhichWayItGoes() {
        typealias Controls = L10n.NativeHome.Feature.AreaControls
        let expected: [AreaControlDomain: (on: String, off: String)] = [
            .light: (Controls.Light.on, Controls.Light.off),
            .fan: (Controls.Fan.on, Controls.Fan.off),
            .switch: (Controls.Switch.on, Controls.Switch.off),
            .coverAwning: (Controls.CoverAwning.on, Controls.CoverAwning.off),
            .coverBlind: (Controls.CoverBlind.on, Controls.CoverBlind.off),
            .coverCurtain: (Controls.CoverCurtain.on, Controls.CoverCurtain.off),
            .coverDamper: (Controls.CoverDamper.on, Controls.CoverDamper.off),
            .coverDoor: (Controls.CoverDoor.on, Controls.CoverDoor.off),
            .coverGarage: (Controls.CoverGarage.on, Controls.CoverGarage.off),
            .coverGate: (Controls.CoverGate.on, Controls.CoverGate.off),
            .coverShade: (Controls.CoverShade.on, Controls.CoverShade.off),
            .coverShutter: (Controls.CoverShutter.on, Controls.CoverShutter.off),
            .coverWindow: (Controls.CoverWindow.on, Controls.CoverWindow.off),
        ]
        #expect(Set(expected.keys) == Set(AreaControlDomain.allCases))
        for (control, words) in expected {
            #expect(strings.areaControl(control, true) == words.on)
            #expect(strings.areaControl(control, false) == words.off)
        }
    }

    @Test func everyWindDirectionHasAWordOfItsOwn() {
        let words = CardinalDirection.allCases.map(DashboardWindDirectionText.text(for:))
        #expect(Set(words).count == CardinalDirection.allCases.count)
        #expect(DashboardWindDirectionText.text(for: .n) == L10n.NativeHome.Weather.CardinalDirection.n)
        #expect(DashboardWindDirectionText.text(for: .wnw) == L10n.NativeHome.Weather.CardinalDirection.wnw)
    }

    @Test func everyKindOfRelatedItemHasAWordOfItsOwn() {
        let words = RelatedItemKind.allCases.map(DashboardRelatedKindText.text(for:))
        #expect(Set(words).count == RelatedItemKind.allCases.count)
        #expect(DashboardRelatedKindText.text(for: .integration) == L10n.NativeHome.MoreInfo.Related.integration)
    }

    @Test func everyUnavailableFeatureHasANameOfItsOwn() {
        let names = DashboardUnavailableFeature.allCases.map(\.name)
        #expect(Set(names).count == DashboardUnavailableFeature.allCases.count)
        #expect(DashboardUnavailableFeature.lockCode.name == L10n.NativeHome.Unavailable.lockCode)
        #expect(DashboardUnavailableFeature.createZone.name == L10n.NativeHome.Unavailable.createZone)
    }

    @Test func theHomeDashboardsWordsAreTheApps() {
        let home = HomeDashboardStrings.app
        #expect(home.areas == L10n.NativeHome.areas)
        #expect(home.welcomeUser == L10n.NativeHome.Welcome.user("{user}"))
        #expect(home.turnOnLightsInArea == L10n.NativeHome.Lights.turnOnArea("{area}"))
        #expect(home.commonControlsNoData == L10n.NativeHome.CommonControls.noData)
    }
}
