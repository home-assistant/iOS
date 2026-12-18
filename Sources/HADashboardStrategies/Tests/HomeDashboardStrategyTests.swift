import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The home dashboard: a list of views that are strategies themselves.
struct HomeDashboardStrategyTests {
    private let resolver = HADashboardStrategyResolver(hass: FixtureHome.snapshot)

    @Test func theOverviewComesFirstThenEveryAreaThenMediaPlayersAndDevices() {
        let dashboard = resolver.homeDashboard()
        #expect(dashboard.views.map(\.id) == [
            "overview",
            "areas-living_room", "areas-kitchen", "areas-bedroom", "areas-garage", "areas-attic",
            "media-players", "other-devices",
        ])
        #expect(dashboard.views.map(\.strategy?.type) == [
            "home-overview",
            "home-area", "home-area", "home-area", "home-area", "home-area",
            "home-media-players", "home-other-devices",
        ])
    }

    @Test func everyViewButTheOverviewIsASubview() {
        let views = resolver.homeDashboard().views
        #expect(views.map(\.isSubview) == [false] + Array(repeating: true, count: views.count - 1))
    }

    @Test func areaViewsAreTitledByTheAreaAndNamedForIt() {
        let view = resolver.homeDashboard().view(atPath: "areas-kitchen")
        #expect(view?.title == "Kitchen")
        #expect(view?.strategy?.options["area"]?.stringValue == "kitchen")
    }

    @Test func viewsHaveTheFrontendsIconsAndTitles() {
        let views = resolver.homeDashboard().views
        #expect(views.first?.icon == "mdi:home")
        #expect(views.first?.title == nil)
        #expect(views.suffix(2).map(\.title) == ["Media players", "Devices"])
        #expect(views.suffix(2).map(\.icon) == ["mdi:multimedia", "mdi:devices"])
    }

    @Test func theTitlesComeFromTheStringsTheCallerPasses() {
        var strings = HomeDashboardStrings()
        strings.mediaPlayers = "Mediaspelers"
        strings.devices = "Apparaten"
        let views = HADashboardStrategyResolver(hass: FixtureHome.snapshot, strings: strings).homeDashboard().views
        #expect(views.suffix(2).map(\.title) == ["Mediaspelers", "Apparaten"])
    }

    @Test func theUsersHiddenEntitiesReachEveryAreaView() {
        let options: HADashboardValue = [
            "type": "home",
            "home_panel": true,
            "light_hidden_entities": ["light.kitchen"],
            "climate_hidden_entities": ["climate.thermostat"],
            "security_hidden_entities": ["lock.garage"],
        ]
        let area = resolver.homeDashboard(options: options).view(atPath: "areas-garage")?.strategy?.options
        #expect(area?["light_hidden_entities"]?.stringArrayValue == ["light.kitchen"])
        #expect(area?["climate_hidden_entities"]?.stringArrayValue == ["climate.thermostat"])
        #expect(area?["security_hidden_entities"]?.stringArrayValue == ["lock.garage"])
        #expect(area?["home_panel"]?.boolValue == true)
    }

    @Test func theOverviewIsHandedTheWholeConfigurationUnderItsOwnType() {
        let options: HADashboardValue = ["type": "home", "favorite_entities": ["light.kitchen"], "home_panel": true]
        let overview = resolver.homeDashboard(options: options).views.first?.strategy?.options
        #expect(overview == ["type": "home-overview", "favorite_entities": ["light.kitchen"], "home_panel": true])
    }

    @Test func whileHomeAssistantStartsTheDashboardSaysSo() {
        var hass = FixtureHome.snapshot
        hass.isRunning = false
        let generated = HomeDashboardStrategy.generate(config: ["type": "home"], hass: hass, strings: .init())
        #expect(generated == ["views": [["type": "sections", "sections": [["cards": [["type": "starting"]]]]]]])
    }

    @Test func inRecoveryModeTheDashboardSaysSo() {
        var hass = FixtureHome.snapshot
        hass.isRecoveryMode = true
        let views = HADashboardStrategyResolver(hass: hass).homeDashboard().views
        #expect(views.count == 1)
        #expect(views.first?.sections.first?.cards.map(\.type) == ["recovery-mode"])
    }

    @Test func aHomeWithoutAreasStillHasItsOverviewMediaPlayersAndDevices() {
        let views = HADashboardStrategyResolver(hass: FixtureHome.empty).homeDashboard().views
        #expect(views.map(\.id) == ["overview", "media-players", "other-devices"])
    }
}
