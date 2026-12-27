import Foundation
import Shared

extension HomeDashboardStrings {
    /// The words of the home dashboard in the app's language.
    ///
    /// The frontend takes them from its own translations, which the app has no copy of, so they
    /// are the app's strings here.
    static var app: HomeDashboardStrings {
        var strings = HomeDashboardStrings()
        strings.areas = FrontendStrings.uiPanelLovelaceStrategyAreasAreas
        strings.otherAreas = FrontendStrings.uiPanelConfigAreasPickerOtherAreas
        strings.devices = FrontendStrings.uiPanelConfigLorawanDevices
        strings.favorites = FrontendStrings.uiPanelLovelaceStrategyHomeFavorites
        strings.summaries = FrontendStrings.uiPanelHomeEditorSummaries
        strings.scenes = FrontendStrings.uiPanelLovelaceStrategyHomeScenes
        strings.automations = FrontendStrings.uiPanelLovelaceStrategyHomeAutomations
        strings.others = FrontendStrings.uiPanelLovelaceStrategyHomeOthers
        strings.unnamedDevice = FrontendStrings.uiComponentsDevicePickerUnnamedDevice

        strings.welcomeUser = FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceStrategyHomeWelcomeUser,
            ["user": "{user}"]
        )
        strings.welcomeTitle = FrontendStrings.uiPanelLovelaceStrategyHomeWelcomeTitle
        strings.welcomeContent = FrontendStrings.uiPanelLovelaceStrategyHomeWelcomeContent
        strings.welcomeAddDevice = FrontendStrings.uiPanelLovelaceStrategyHomeWelcomeAddDevice
        strings.welcomeEditAreas = FrontendStrings.uiPanelLovelaceStrategyHomeWelcomeEditAreas

        strings.lights = FrontendStrings.uiPanelLovelaceStrategyLightLights
        strings.otherLights = FrontendStrings.uiPanelLovelaceStrategyLightOtherLights
        strings.otherDevices = FrontendStrings.uiPanelLovelaceStrategyClimateOtherDevices
        strings.activeAlerts = FrontendStrings.uiPanelLovelaceStrategySecurityActiveAlerts
        strings.activity = FrontendStrings.uiPanelLovelaceStrategySecurityActivity
        strings.temperature = FrontendStrings.uiCardWeatherAttributesTemperature
        strings.humidity = FrontendStrings.uiCardWeatherAttributesHumidity
        strings.climate = FrontendStrings.uiPanelLovelaceStrategyAreasGroupsClimate
        strings.security = FrontendStrings.uiPanelLovelaceStrategyAreasGroupsSecurity
        strings.maintenance = FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListMaintenance
        strings.mediaPlayers = FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListMediaPlayers
        strings.otherMediaPlayers = FrontendStrings.uiPanelLovelaceStrategyHomeMediaPlayersOtherMediaPlayers
        strings.weather = FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListWeather
        strings.energy = FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListEnergy
        strings.alerts = FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListAlerts
        strings.persons = FrontendStrings.uiPanelLovelaceStrategyHomeSummaryListPersons

        strings.lightsOff = FrontendStrings.uiPanelLovelaceStrategyLightOff
        strings.lightsOn = FrontendStrings.uiPanelLovelaceStrategyLightOn
        strings.turnOnLightsInArea = FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceStrategyLightTurnOnArea,
            ["area": "{area}"]
        )
        strings.turnOffLightsInArea = FrontendStrings.format(
            FrontendStrings.uiPanelLovelaceStrategyLightTurnOffArea,
            ["area": "{area}"]
        )

        strings.areaNoDevicesTitle = FrontendStrings.uiPanelLovelaceStrategyHomeAreaNoDevicesTitle
        strings.areaNoDevicesContent = FrontendStrings.uiPanelLovelaceStrategyHomeAreaNoDevicesContent
        strings.areaAddDevice = FrontendStrings.uiPanelLovelaceStrategyHomeAreaNoDevicesAddDevice
        strings.areaAssignDevice = FrontendStrings.uiPanelLovelaceStrategyHomeAreaNoDevicesAssignDevice

        strings.assignArea = FrontendStrings.uiPanelLovelaceStrategyHomeOtherDevicesAssignArea
        strings.allOrganizedTitle = FrontendStrings.uiPanelLovelaceStrategyHomeOtherDevicesAllOrganizedTitle
        strings.allOrganizedContent = FrontendStrings.uiPanelLovelaceStrategyHomeOtherDevicesAllOrganizedContent

        strings.commonControlsNotLoaded = FrontendStrings.uiPanelLovelaceStrategyCommonControlsNotLoaded
        strings.commonControlsNoData = FrontendStrings.uiPanelLovelaceStrategyCommonControlsNoData
        return strings
    }
}
