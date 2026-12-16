import Foundation
import Shared

extension HomeDashboardStrings {
    /// The words of the home dashboard in the app's language.
    ///
    /// The frontend takes them from its own translations, which the app has no copy of, so they
    /// are the app's strings here.
    static var app: HomeDashboardStrings {
        typealias Strings = L10n.NativeHome
        var strings = HomeDashboardStrings()
        strings.areas = Strings.areas
        strings.otherAreas = Strings.otherAreas
        strings.devices = Strings.devices
        strings.favorites = Strings.favorites
        strings.summaries = Strings.summaries
        strings.scenes = Strings.scenes
        strings.automations = Strings.automations
        strings.others = Strings.others
        strings.unnamedDevice = Strings.unnamedDevice

        strings.welcomeUser = Strings.Welcome.user("{user}")
        strings.welcomeTitle = Strings.Welcome.title
        strings.welcomeContent = Strings.Welcome.content
        strings.welcomeAddDevice = Strings.Welcome.addDevice
        strings.welcomeEditAreas = Strings.Welcome.editAreas

        strings.lights = Strings.Summary.lights
        strings.otherLights = Strings.otherLights
        strings.otherDevices = Strings.OtherDevices.title
        strings.activeAlerts = Strings.Security.activeAlerts
        strings.activity = Strings.Security.activity
        strings.temperature = Strings.Sensor.temperature
        strings.humidity = Strings.Sensor.humidity
        strings.climate = Strings.Summary.climate
        strings.security = Strings.Summary.security
        strings.maintenance = Strings.Summary.maintenance
        strings.mediaPlayers = Strings.Summary.mediaPlayers
        strings.otherMediaPlayers = Strings.Summary.otherMediaPlayers
        strings.weather = Strings.Summary.weather
        strings.energy = Strings.Summary.energy
        strings.alerts = Strings.Summary.alerts
        strings.persons = Strings.Summary.persons

        strings.lightsOff = Strings.Lights.off
        strings.lightsOn = Strings.Lights.on
        strings.turnOnLightsInArea = Strings.Lights.turnOnArea("{area}")
        strings.turnOffLightsInArea = Strings.Lights.turnOffArea("{area}")

        strings.areaNoDevicesTitle = Strings.Area.NoDevices.title
        strings.areaNoDevicesContent = Strings.Area.NoDevices.content
        strings.areaAddDevice = Strings.Area.NoDevices.addDevice
        strings.areaAssignDevice = Strings.Area.NoDevices.assignDevice

        strings.assignArea = Strings.OtherDevices.assignArea
        strings.allOrganizedTitle = Strings.OtherDevices.AllOrganized.title
        strings.allOrganizedContent = Strings.OtherDevices.AllOrganized.content

        strings.commonControlsNotLoaded = Strings.CommonControls.notLoaded
        strings.commonControlsNoData = Strings.CommonControls.noData
        return strings
    }
}
