import HADashboardKit
import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The dashboards' words are the app's translations, the ones that take a value too.
struct DashboardStringsAppTests {
    private let strings = DashboardStrings.app

    @Test func theWordsThatTakeAValueAreTheApps() {
        #expect(
            strings.confirmAction("Restart") == FrontendStrings
                .format(FrontendStrings.uiPanelLovelaceCardsActionsActionConfirmation, ["action": "Restart"])
        )
        #expect(
            strings.distributionDomainMismatch("light") == FrontendStrings
                .format(FrontendStrings.uiPanelLovelaceCardsDistributionDomainMismatch, ["domains": "light"])
        )
        #expect(
            strings.distributionDeviceClassMismatch("power") == FrontendStrings
                .format(FrontendStrings.uiPanelLovelaceCardsDistributionDeviceClassMismatch, ["classes": "power"])
        )
        for count in [1, 2] {
            #expect(
                strings.todoList.deleteConfirmText(count) == FrontendStrings
                    .format(FrontendStrings.uiPanelLovelaceCardsTodoListDeleteConfirmText, ["number": count])
            )
        }
        #expect(strings.todoList.deleteConfirmText(1) != strings.todoList.deleteConfirmText(2))
        #expect(
            strings.timerList.pausedName("Tea") == FrontendStrings
                .format(FrontendStrings.uiComponentsTimerListPausedName, ["name": "Tea"])
        )
        #expect(
            strings.timerList.finishedName("Tea") == FrontendStrings
                .format(FrontendStrings.uiComponentsTimerListFinishedName, ["name": "Tea"])
        )
        #expect(
            strings.settingsDeleteConfirmation("Lamp") == FrontendStrings
                .format(FrontendStrings.uiDialogsEntityRegistryEditorConfirmDelete, ["entity_name": "Lamp"])
        )
        #expect(
            strings.settingsMainEntity("Hub") == FrontendStrings
                .format(FrontendStrings.uiDialogsEntityRegistryEditorMainEntity, ["device": "Hub"])
        )
        #expect(
            strings.settingsTypeDefault("Switch") == FrontendStrings
                .format(FrontendStrings.uiDialogsEntityRegistryEditorTypeDefault, ["type": "Switch"])
        )
        #expect(
            strings.settingsPrecisionDefault("1.0") == FrontendStrings
                .format(FrontendStrings.uiDialogsEntityRegistryEditorPrecisionDefault, ["value": "1.0"])
        )
        #expect(
            strings.settingsDisabledBy("user") == FrontendStrings
                .format(FrontendStrings.uiDialogsEntityRegistryEditorEnabledCause, ["cause": "user"])
        )
        #expect(
            strings.logbookByUser("Ann") == FrontendStrings
                .format(FrontendStrings.uiComponentsLogbookCauseBy, ["name": "Ann"])
        )
        #expect(
            strings.logbookVia("Hue") == FrontendStrings
                .format(FrontendStrings.uiComponentsLogbookCauseVia, ["name": "Hue"])
        )
        #expect(strings.cardNotAvailableMessage("map") == L10n.NativeHome.UnsupportedCard.message("map"))
        #expect(strings.featureNotAvailable("fan-speed") == L10n.NativeHome.Unsupported.cardFeature("fan-speed"))
        #expect(strings.scriptRunningParallel(2) == FrontendStrings.format(
            FrontendStrings.uiCardScriptRunningParallel,
            ["active": 2]
        ))
        #expect(strings.scriptRunningQueued(3) == FrontendStrings.format(
            FrontendStrings.uiCardScriptRunningQueued,
            ["queued": 3]
        ))
        #expect(
            strings.toggleEntity("Lamp") == FrontendStrings
                .format(FrontendStrings.uiComponentsEntityEntityToggleToggle, ["name": "Lamp"])
        )
        #expect(
            strings.turnEntityOn("Lamp") == FrontendStrings
                .format(FrontendStrings.uiComponentsEntityEntityToggleTurnOn, ["name": "Lamp"])
        )
        #expect(
            strings.turnEntityOff("Lamp") == FrontendStrings
                .format(FrontendStrings.uiComponentsEntityEntityToggleTurnOff, ["name": "Lamp"])
        )
        #expect(
            strings.coverRequested("50 %") == FrontendStrings
                .format(FrontendStrings.uiDialogsMoreInfoControlCoverRequested, ["value": "50 %"])
        )
        #expect(
            strings.coverCurrently("40 %") == FrontendStrings
                .format(FrontendStrings.uiDialogsMoreInfoControlCoverCurrently, ["value": "40 %"])
        )
        #expect(
            strings.coverSetPosition("30 %") == FrontendStrings
                .format(FrontendStrings.uiDialogsMoreInfoControlCoverFavoritePositionSet, ["value": "30 %"])
        )
        #expect(
            strings.coverSetTiltPosition("20 %") == FrontendStrings
                .format(FrontendStrings.uiDialogsMoreInfoControlCoverFavoriteTiltPositionSet, ["value": "20 %"])
        )
        #expect(strings.lightFavoriteColor(4) == FrontendStrings.format(
            FrontendStrings.uiDialogsMoreInfoControlLightFavoriteColorSet,
            ["number": 4]
        ))
        #expect(strings.hvacModeName("heat") == ClimateHvacMode.localizedTitle(forMode: "heat"))
        #expect(
            strings.timerStartPreset("5 min") == FrontendStrings
                .format(FrontendStrings.uiDialogsMoreInfoControlTimerPresetSet, ["value": "5 min"])
        )
        #expect(strings.weatherCardinalDirection(.sw) == FrontendStrings.uiCardWeatherCardinalDirectionSw)
        #expect(strings.relatedKind(.script) == FrontendStrings.uiComponentsRelatedItemsScript)
        #expect(strings.summaryText(.lights(on: 0)) == FrontendStrings.uiCardHomeSummaryAllLightsOff)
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
        #expect(app.profileUserPreferences == FrontendStrings.uiPanelProfileUserPreferencesHeader)
        #expect(app.profileDashboardHome == FrontendStrings.uiPanelProfileDashboardHome)
    }

    /// A shortcut without a name of its own is called what the page it leads to is, and the picker
    /// of pages names every group and every page the app adds to the server's.
    @Test func thePagesAShortcutCanLeadToAreNamed() {
        let words = strings.navigation
        #expect(words.panelTitles == DashboardsManagementStrings.app.panelTitles)
        #expect(
            words.panelTitles["light"] == FrontendStrings.panelLight
        )
        #expect(Set(words.routeTitles.keys) == Set(NavigationConfigRoute.allCases))
        #expect(words.routeTitles[.devices] == FrontendStrings.uiPanelConfigDevicesCaption)
        #expect(words.groupTitles[.otherRoutes] == FrontendStrings.uiComponentsNavigationPickerOtherRoutes)
        #expect(words.groupTitles[.views] == FrontendStrings.uiComponentsNavigationPickerViews)
        #expect(words.assist == FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist)
    }

    @Test func aStatisticTypeIsCalledWhatTheAppCallsIt() {
        #expect(strings.statisticType(.change) == FrontendStrings.uiComponentsStatisticsChartsStatisticTypesChange)
        #expect(strings.statisticType(.state) == FrontendStrings.uiComponentsStatisticsChartsStatisticTypesState)
        #expect(strings.statisticType(.sum) == FrontendStrings.uiComponentsStatisticsChartsStatisticTypesSum)
        #expect(strings.statisticType(.min) == FrontendStrings.uiComponentsStatisticsChartsStatisticTypesMin)
        #expect(strings.statisticType(.max) == FrontendStrings.uiComponentsStatisticsChartsStatisticTypesMax)
        #expect(strings.statisticType(.mean) == FrontendStrings.uiComponentsStatisticsChartsStatisticTypesMean)
        #expect(strings.statisticType(.unknown) == HADashboardStatisticType.unknown.rawValue)
        #expect(
            Set(HADashboardStatisticType.allCases.map(strings.statisticType)).count
                == HADashboardStatisticType.allCases.count
        )
    }

    @Test func editingAnEntityIsNamedByItsDomain() {
        #expect(
            strings.moreInfoEditEntity("automation") == FrontendStrings
                .uiDialogsMoreInfoControlEditDomainAutomation
        )
        #expect(strings.moreInfoEditEntity("script") == FrontendStrings.uiDialogsMoreInfoControlEditDomainScript)
        #expect(strings.moreInfoEditEntity("scene") == FrontendStrings.uiDialogsMoreInfoControlEditDomainScene)
        #expect(strings.moreInfoEditEntity("person") == FrontendStrings.uiDialogsMoreInfoControlEditDomainPerson)
        #expect(strings.moreInfoEditEntity("light") == FrontendStrings.uiDialogsMoreInfoControlEdit)
        #expect(strings.moreInfoEditEntity("not_a_domain") == FrontendStrings.uiDialogsMoreInfoControlEdit)
    }

    @Test func whatAnEntityIsAddedToIsNamed() {
        #expect(
            strings.addToElement(.automationTrigger) == FrontendStrings
                .uiDialogsMoreInfoControlAddToActionOptionsAutomationTrigger
        )
        #expect(
            strings.addToElement(.automationCondition) == FrontendStrings
                .uiDialogsMoreInfoControlAddToActionOptionsAutomationCondition
        )
        #expect(
            strings.addToElement(.automationAction) == FrontendStrings
                .uiDialogsMoreInfoControlAddToActionOptionsScriptAction
        )
        #expect(
            strings.addToElement(.scriptAction) == FrontendStrings
                .uiDialogsMoreInfoControlAddToActionOptionsScriptAction
        )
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
        #expect(strings.repairsCount(0) == FrontendStrings.uiCardRepairsNoIssues)
        #expect(strings.repairsCount(1) == FrontendStrings.format(
            FrontendStrings.uiCardRepairsCountIssues,
            ["count": 1]
        ))
        #expect(strings.repairsCount(4) == FrontendStrings.format(
            FrontendStrings.uiCardRepairsCountIssues,
            ["count": 4]
        ))
        #expect(strings.updatesCount(0) == FrontendStrings.uiCardUpdatesNoUpdates)
        #expect(strings.updatesCount(1) == FrontendStrings.format(
            FrontendStrings.uiCardUpdatesCountUpdates,
            ["count": 1]
        ))
        #expect(strings.updatesCount(3) == FrontendStrings.format(
            FrontendStrings.uiCardUpdatesCountUpdates,
            ["count": 3]
        ))
        #expect(strings.discoveredDevicesCount(0) == FrontendStrings.uiCardDiscoveredDevicesNoDevices)
        #expect(strings.discoveredDevicesCount(1) == FrontendStrings.format(
            FrontendStrings.uiCardDiscoveredDevicesCountDevices,
            ["count": 1]
        ))
        #expect(strings.discoveredDevicesCount(2) == FrontendStrings.format(
            FrontendStrings.uiCardDiscoveredDevicesCountDevices,
            ["count": 2]
        ))
    }

    @Test func anAreaControlSaysWhichWayItGoes() {
        let expected: [AreaControlDomain: (on: String, off: String)] = [
            .light: (
                FrontendStrings.uiCardFeaturesAreaControlsLightOn,
                FrontendStrings.uiCardFeaturesAreaControlsLightOff
            ),
            .fan: (FrontendStrings.uiCardFeaturesAreaControlsFanOn, FrontendStrings.uiCardFeaturesAreaControlsFanOff),
            .switch: (
                FrontendStrings.uiCardFeaturesAreaControlsSwitchOn,
                FrontendStrings.uiCardFeaturesAreaControlsSwitchOff
            ),
            .coverAwning: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverAwningOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverAwningOff
            ),
            .coverBlind: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverBlindOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverBlindOff
            ),
            .coverCurtain: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverCurtainOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverCurtainOff
            ),
            .coverDamper: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverDamperOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverDamperOff
            ),
            .coverDoor: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverDoorOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverDoorOff
            ),
            .coverGarage: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverGarageOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverGarageOff
            ),
            .coverGate: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverGateOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverGateOff
            ),
            .coverShade: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverShadeOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverShadeOff
            ),
            .coverShutter: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverShutterOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverShutterOff
            ),
            .coverWindow: (
                FrontendStrings.uiCardFeaturesAreaControlsCoverWindowOn,
                FrontendStrings.uiCardFeaturesAreaControlsCoverWindowOff
            ),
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
        #expect(DashboardWindDirectionText.text(for: .n) == FrontendStrings.uiCardWeatherCardinalDirectionN)
        #expect(DashboardWindDirectionText.text(for: .wnw) == FrontendStrings.uiCardWeatherCardinalDirectionWnw)
    }

    @Test func everyKindOfRelatedItemHasAWordOfItsOwn() {
        let words = RelatedItemKind.allCases.map(DashboardRelatedKindText.text(for:))
        #expect(Set(words).count == RelatedItemKind.allCases.count)
        #expect(DashboardRelatedKindText.text(for: .integration) == FrontendStrings.uiComponentsRelatedItemsIntegration)
    }

    @Test func everyUnavailableFeatureHasANameOfItsOwn() {
        let names = DashboardUnavailableFeature.allCases.map(\.name)
        #expect(Set(names).count == DashboardUnavailableFeature.allCases.count)
        #expect(DashboardUnavailableFeature.lockCode.name == L10n.NativeHome.Unavailable.lockCode)
        #expect(DashboardUnavailableFeature.createZone.name == L10n.NativeHome.Unavailable.createZone)
    }

    @Test func theHomeDashboardsWordsAreTheApps() {
        let home = HomeDashboardStrings.app
        #expect(home.areas == FrontendStrings.uiPanelLovelaceStrategyAreasAreas)
        #expect(home.welcomeUser == FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceStrategyHomeWelcomeUser,
            ["user": "{user}"]
        ))
        #expect(home.turnOnLightsInArea == FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceStrategyLightTurnOnArea,
            ["area": "{area}"]
        ))
        #expect(home.commonControlsNoData == FrontendStrings.uiPanelLovelaceStrategyCommonControlsNoData)
    }

    /// The package's own words are the frontend's English, so the keys are shown in their place.
    @Test(.isolatedEnvironment)
    func theLiveEnergyWordsAreTheFrontends() {
        let keys: Set = [
            "ui::panel::config::energy::gas::dialog::gas_flow_rate",
            "ui::panel::config::energy::water::dialog::water_flow_rate",
            "ui::panel::lovelace::cards::energy::power_total_title",
            "ui::panel::lovelace::cards::energy::power_graph::usage",
            "ui::panel::lovelace::cards::energy::energy_devices_detail_graph::other",
        ]
        Current.localized.add(stringProvider: { keys.contains($0.key) ? $0.key : nil })

        let words = DashboardPanelStrings.app
        #expect(Set([
            words.energyBadgeGasFlow,
            words.energyBadgeWaterFlow,
            words.energyBadgePower,
            words.energyGraphConsumption,
            words.energyGraphOther,
        ]) == keys)
        #expect(words.energyGraphConsumption == "ui::panel::lovelace::cards::energy::power_graph::usage")
        #expect(words.energyGraphOther == "ui::panel::lovelace::cards::energy::energy_devices_detail_graph::other")
    }
}
