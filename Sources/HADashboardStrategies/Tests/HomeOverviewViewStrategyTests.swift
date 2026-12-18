import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// The overview of the home dashboard: favorites, summaries, and the areas floor by floor.
struct HomeOverviewViewStrategyTests {
    private func overview(
        _ config: HADashboardValue = ["type": "home-overview", "home_panel": true],
        hass: HomeAssistantSnapshot = FixtureHome.snapshot
    ) -> HADashboardValue {
        HomeOverviewViewStrategy.generate(config: config, hass: hass, strings: HomeDashboardStrings())
    }

    /// The summaries and shortcuts of the phone layout, without their heading.
    private func summaryCards(_ view: HADashboardValue) -> [HADashboardValue] {
        let section = view.list("sections").first { $0.headings.first == "Summaries" }
        return Array((section?.list("cards") ?? []).dropFirst())
    }

    private func summaryKeys(_ view: HADashboardValue) -> [String] {
        summaryCards(view).compactMap { $0["summary"]?.stringValue ?? $0["entity"]?.stringValue }
    }

    // MARK: - Areas

    @Test func everyFloorWithAreasIsASectionAndTheRestGoUnderOtherAreas() {
        let sections = overview().list("sections")
        #expect(sections.map(\.headings) == [["Summaries"], ["Ground floor"], ["Upstairs"], ["Other areas"]])
        #expect(sections[1].list("cards").compactMap { $0["area"]?.stringValue } == ["living_room", "kitchen"])
        #expect(sections[2].list("cards").compactMap { $0["area"]?.stringValue } == ["bedroom", "attic"])
        #expect(sections[3].list("cards").compactMap { $0["area"]?.stringValue } == ["garage"])
        #expect(sections.dropFirst().allSatisfy { $0["column_span"]?.intValue == 3 })
    }

    @Test func aFloorHeadingHasTheFloorsIcon() {
        let headings = overview().list("sections").dropFirst().map { $0.list("cards").first?["icon"]?.stringValue }
        #expect(headings == ["mdi:home-floor-0", "mdi:home-floor-1", nil])
    }

    @Test func anAreaCardShowsTheTemperatureOnlyWhenTheAreaHasASensorForIt() {
        let ground = overview().list("sections")[1].list("cards")
        let livingRoom = ground.first { $0["area"]?.stringValue == "living_room" }
        let kitchen = ground.first { $0["area"]?.stringValue == "kitchen" }
        #expect(livingRoom?["sensor_classes"] == ["temperature"])
        #expect(kitchen?["sensor_classes"] == [])
        #expect(kitchen?["tap_action"] == ["action": "navigate", "navigation_path": "areas-kitchen"])
    }

    @Test func theDevicesInNoAreaGetATileThatOpensTheirView() {
        let other = overview().list("sections")[3].list("cards")
        let tile = other.last
        #expect(tile?["entity"]?.stringValue == "zone.home")
        #expect(tile?["name"]?.stringValue == "Devices")
        #expect(tile?["tap_action"] == ["action": "navigate", "navigation_path": "other-devices"])
    }

    @Test func withoutDevicesInNoAreaThereIsNoDevicesTile() {
        var hass = FixtureHome.snapshot
        hass.states["sensor.printer_ink"] = nil
        hass.states["sensor.printer_status"] = nil
        let other = overview(hass: hass).list("sections")[3]
        #expect(other.cardTypes == ["heading", "area"])
    }

    @Test func aDiagnosticEntityDoesNotMakeADeviceShow() {
        var hass = FixtureHome.snapshot
        hass.states["sensor.printer_ink"] = nil
        #expect(overview(hass: hass).list("sections")[3].cardTypes == ["heading", "area"])
    }

    @Test func withOneFloorItsAreasGoUnderAreasAndTheDevicesUnderDevices() {
        var hass = FixtureHome.snapshot
        hass.floors = [FixtureHome.floors[0]]
        hass.areas = FixtureHome.areas.filter { $0.floorId == "ground" }
        let sections = overview(hass: hass).list("sections")
        #expect(sections.map(\.headings) == [["Summaries"], ["Areas"], ["Devices"]])
        #expect(sections[2].cardTypes == ["heading", "tile"])
    }

    @Test func withoutFloorsEveryAreaGoesUnderAreas() {
        var hass = FixtureHome.snapshot
        hass.floors = []
        hass.areas = FixtureHome.areas.map { DashboardArea(areaId: $0.areaId, name: $0.name) }
        let sections = overview(hass: hass).list("sections")
        #expect(sections.map(\.headings) == [["Summaries"], ["Areas"]])
        #expect(sections[1].list("cards").compactMap { $0["area"]?.stringValue } == [
            "living_room", "kitchen", "bedroom", "garage", "attic",
        ])
    }

    @Test func withoutFloorsOrAreasTheDevicesTileHasNoHeading() {
        var hass = FixtureHome.snapshot
        hass.floors = []
        hass.areas = []
        let sections = overview(hass: hass).list("sections")
        #expect(sections.last?.cardTypes == ["tile"])
    }

    // MARK: - Summaries

    @Test func theSummariesAreTheSystemCardsThenTheBuiltInsInTheirDefaultOrder() {
        let cards = summaryCards(overview())
        #expect(cards.prefix(3).compactMap { $0["type"]?.stringValue } == ["repairs", "updates", "discovered-devices"])
        #expect(summaryKeys(overview()) == [
            "light", "climate", "security", "media_players", "maintenance", "weather.backyard", "energy",
        ])
    }

    @Test func theWeatherSummaryIsTheFirstWeatherEntityById() {
        let weather = summaryCards(overview()).first { $0["type"]?.stringValue == "tile" }
        #expect(weather == [
            "type": "tile",
            "entity": "weather.backyard",
            "name": "Weather",
            "state_content": ["temperature", "state"],
            // On a phone every summary takes half the width.
            "grid_options": ["columns": 6],
        ])
    }

    @Test func aSummaryNeedsItsPanel() {
        var hass = FixtureHome.snapshot
        hass.panels = ["home"]
        // Media players and the weather have no panel of their own.
        #expect(summaryKeys(overview(hass: hass)) == ["media_players", "weather.backyard"])
    }

    @Test func aSummaryNeedsSomethingToSummarize() {
        let config: HADashboardValue = [
            "type": "home-overview",
            "light_hidden_entities": [
                "light.living_room_ceiling", "light.living_room_lamp", "light.kitchen", "light.bedroom_lamp",
                "light.porch", "light.downstairs",
            ],
        ]
        #expect(!summaryKeys(overview(config)).contains("light"))
    }

    @Test func theEnergySummaryNeedsGridConsumption() {
        var hass = FixtureHome.snapshot
        hass.energyPreferences = DashboardEnergyPreferences(hasGridConsumption: false)
        #expect(!summaryKeys(overview(hass: hass)).contains("energy"))
    }

    @Test func theMaintenanceSummaryLeavesPhonesAndHomeBatteriesOut() {
        var hass = FixtureHome.snapshot
        for entityId in ["sensor.remote_battery", "sensor.coffee_machine_battery", "binary_sensor.dishwasher_problem"] {
            hass.states[entityId] = nil
        }
        // What is left is the phone's battery, which people charge themselves.
        #expect(!summaryKeys(overview(hass: hass)).contains("maintenance"))
    }

    @Test func anAreasTemperatureSensorIsEnoughForAClimateSummary() {
        var hass = FixtureHome.snapshot
        for entityId in ["climate.thermostat", "binary_sensor.kitchen_window", "cover.bedroom_blind"] {
            hass.states[entityId] = nil
        }
        #expect(summaryKeys(overview(hass: hass)).contains("climate"))
        let hidden: HADashboardValue = [
            "type": "home-overview",
            "climate_hidden_entities": ["sensor.living_room_temperature", "sensor.living_room_humidity"],
        ]
        #expect(!summaryKeys(overview(hidden, hass: hass)).contains("climate"))
    }

    @Test func theHiddenEntitiesGoWithTheSummaryCard() {
        let config: HADashboardValue = ["type": "home-overview", "light_hidden_entities": ["light.porch"]]
        let light = summaryCards(overview(config)).first { $0["summary"]?.stringValue == "light" }
        #expect(light == [
            "type": "home-summary",
            "summary": "light",
            "hidden_entities": ["light.porch"],
            "tap_action": ["action": "navigate", "navigation_path": "/light?historyBack=1"],
            "grid_options": ["columns": 6],
        ])
    }

    @Test func maintenanceAndEnergyLeadBackHomeFromTheHomePanel() {
        func path(_ summary: String, _ config: HADashboardValue) -> String? {
            summaryCards(overview(config))
                .first { $0["summary"]?.stringValue == summary }?["tap_action"]?["navigation_path"]?.stringValue
        }
        #expect(path("energy", ["home_panel": true]) == "/energy?historyBack=1&backPath=/home")
        #expect(path("maintenance", ["home_panel": true]) == "/maintenance?historyBack=1&backPath=/home")
        #expect(path("energy", [:]) == "/energy?historyBack=1")
    }

    @Test func theUsersOrderHiddenSummariesAndShortcutsAreFollowed() {
        let config: HADashboardValue = [
            "type": "home-overview",
            "shortcuts": [
                ["type": "summary", "key": "energy"],
                ["type": "custom", "path": "/garden", "label": "Garden", "icon": "mdi:flower", "color": "green"],
                ["type": "summary", "key": "light", "hidden": true],
            ],
        ]
        let view = overview(config)
        #expect(summaryKeys(view) == [
            "energy", "climate", "security", "media_players", "maintenance", "weather.backyard",
        ])
        let shortcut = summaryCards(view).first { $0["type"]?.stringValue == "shortcut" }
        #expect(shortcut == [
            "type": "shortcut",
            "label": "Garden",
            "icon": "mdi:flower",
            "color": "green",
            "tap_action": ["action": "navigate", "navigation_path": "/garden"],
            "grid_options": ["columns": 6],
        ])
    }

    @Test func onAWideScreenTheSummariesAreInTheSidebar() throws {
        let view = overview()
        let sidebar = try #require(view["sidebar"])
        #expect(sidebar["visibility"] == [["condition": "view_columns", "min": 2]])
        let cards = sidebar.list("sections").first?.list("cards") ?? []
        #expect(cards.count == summaryCards(view).count + 1)
        #expect(cards.dropFirst().allSatisfy { $0["grid_options"] == ["columns": 12] })
        let phone = view.list("sections").first
        #expect(phone?["visibility"] == [["condition": "view_columns", "max": 1]])
    }

    // MARK: - Alerts

    @Test func onlyAlertsOfAlertSeverityGetTheAlertsCard() throws {
        let config: HADashboardValue = [
            "type": "home-overview",
            "alert_entities": [
                ["entity": "alarm_control_panel.home"],
                ["entity": "lock.garage"],
                ["entity": "binary_sensor.hallway_smoke"],
                ["entity": "cover.garage_door", "severity": "alert"],
            ],
        ]
        let sections = overview(config).list("sections")
        let alerts = try #require(sections.first?.list("cards").first)
        #expect(alerts["summary"]?.stringValue == "alerts")
        #expect(SecurityAlertEntity.list(from: alerts["alert_entities"]).map(\.entity) == [
            "alarm_control_panel.home", "binary_sensor.hallway_smoke", "cover.garage_door",
        ])
        let conditions = alerts["visibility"]?.arrayValue?.first?.list("conditions") ?? []
        #expect(conditions.compactMap { $0.list("conditions").first?["state"]?.stringValue } == [
            "triggered", "on", "open",
        ])
    }

    @Test func aLocksActiveStatesAreAList() {
        let config: HADashboardValue = [
            "type": "home-overview",
            "alert_entities": [["entity": "lock.garage", "severity": "alert"]],
        ]
        let alerts = overview(config).list("sections").first?.list("cards").first
        let condition = alerts?["visibility"]?.arrayValue?.first?.list("conditions").first?.list("conditions").first
        #expect(condition?["state"] == ["jammed", "unlocked", "open"])
    }

    @Test func withNothingButAlertsTheEmptyStateShowsWhileNoneIsActive() throws {
        var hass = FixtureHome.empty
        hass.states["alarm_control_panel.home"] = DashboardEntityState(
            entityId: "alarm_control_panel.home",
            state: "disarmed"
        )
        hass.panels = []
        let config: HADashboardValue = [
            "type": "home-overview",
            "alert_entities": [["entity": "alarm_control_panel.home"]],
        ]
        let sections = overview(config, hass: hass).list("sections")
        let conditional = try #require(sections.first?.list("cards").first)
        #expect(conditional["type"]?.stringValue == "conditional")
        #expect(conditional["card"]?["type"]?.stringValue == "empty-state")
        #expect(conditional.list("conditions").first?["condition"]?.stringValue == "not")
    }

    // MARK: - Favorites

    @Test func withoutTheUsagePredictionIntegrationThereAreNoSuggestions() {
        #expect(!overview().list("sections").contains { $0.headings == ["Favorites"] })
    }

    @Test func pinnedFavoritesShowEvenWithoutSuggestions() throws {
        let config: HADashboardValue = [
            "type": "home-overview",
            "favorite_entities": ["light.kitchen", "camera.driveway", "sensor.gone"],
        ]
        let favorites = try #require(overview(config).list("sections").first { $0.headings == ["Favorites"] })
        #expect(favorites.cardEntities == ["light.kitchen", "camera.driveway"])
        #expect(favorites.cardTypes == ["heading", "tile", "picture-entity"])
        #expect(favorites["column_span"]?.intValue == 3)
        let tile = favorites.list("cards")[1]
        #expect(tile["state_content"] == ["state", "area_name"])
    }

    @Test func suggestionsCanBeSwitchedOff() throws {
        let config: HADashboardValue = [
            "type": "home-overview",
            "hide_suggested_entities": true,
            "favorite_entities": ["light.kitchen"],
        ]
        let favorites = try #require(
            overview(config, hass: FixtureHome.withPredictions).list("sections").first { $0.headings == ["Favorites"] }
        )
        #expect(favorites.cardEntities == ["light.kitchen"])
        let none: HADashboardValue = ["type": "home-overview", "hide_suggested_entities": true]
        #expect(!overview(none, hass: FixtureHome.withPredictions).list("sections").contains {
            $0.headings == ["Favorites"]
        })
    }

    @Test func suggestionsFillTheFavoritesLeavingOutHiddenAndMissingEntities() throws {
        let favorites = try #require(
            overview(hass: FixtureHome.withPredictions).list("sections").first { $0.headings == ["Favorites"] }
        )
        #expect(favorites.cardEntities == ["light.kitchen", "camera.driveway", "switch.coffee_machine"])
    }

    // MARK: - Header and empty state

    @Test func theWelcomeGreetsTheUserUnlessTheyHidIt() {
        #expect(overview()["header"]?["card"]?["content"]?.stringValue == "## Welcome {{ user }}")
        #expect(overview(["type": "home-overview", "hide_welcome_message": true])["header"] == nil)
    }

    @Test func aHomeWithNothingInItShowsTheEmptyState() throws {
        var hass = FixtureHome.empty
        hass.panels = []
        let view = overview(hass: hass)
        #expect(view["type"]?.stringValue == "panel")
        let card = try #require(view.list("cards").first)
        #expect(card["type"]?.stringValue == "empty-state")
        #expect(card.list("buttons").count == 2)
    }

    @Test func onlyAnAdministratorOnTheHomePanelGetsTheEmptyStatesButtons() {
        var hass = FixtureHome.empty
        hass.panels = []
        #expect(overview(["type": "home-overview"], hass: hass).list("cards").first?["buttons"] == nil)
        hass.user = DashboardUser(id: "guest")
        #expect(overview(hass: hass).list("cards").first?["buttons"] == nil)
    }
}
