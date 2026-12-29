import Foundation
import HAKit
@testable import HomeAssistant
import Shared
import SharedTesting
import Testing
import UIKit

@Suite(.isolatedEnvironment)
@MainActor
struct CarPlayDashboardContentBuilderTests {
    private func entity(_ id: String, _ state: String, attributes: [String: Any] = [:]) throws -> HAEntity {
        try HAEntity(
            entityId: id,
            state: state,
            lastChanged: Date(),
            lastUpdated: Date(),
            attributes: attributes,
            context: .init(id: "", userId: "", parentId: "")
        )
    }

    private func sections(
        _ yaml: String,
        page: CarPlayDashboardPage = .dashboard(urlPath: "dashboard-car", viewPath: nil),
        actionable: Set<HomeSummary> = []
    ) throws -> [CarPlayDashboardSection] {
        let context = try DashboardContext(
            hass: HomeAssistantSnapshot(areas: [
                DashboardArea(areaId: "kitchen", name: "Kitchen", temperatureEntityId: "sensor.temperature"),
            ]),
            states: DashboardStateStore(entities: [
                entity("light.ceiling", "on", attributes: ["friendly_name": "Ceiling"]),
                entity("lock.door", "locked", attributes: ["friendly_name": "Door"]),
                entity("climate.home", "heat", attributes: ["friendly_name": "Heating"]),
                entity("camera.porch", "recording", attributes: ["friendly_name": "Porch"]),
                entity("weather.home", "sunny", attributes: ["friendly_name": "Weather"]),
                entity("sensor.temperature", "21", attributes: ["friendly_name": "Temperature"]),
            ])
        )
        let dashboard = try HADashboardParser.dashboard(yaml: yaml)
        let view = try #require(dashboard.views.first)
        return CarPlayDashboardContentBuilder.sections(
            of: view,
            on: page,
            serverId: "server",
            context: context,
            isDashboard: { $0 == "dashboard-car" },
            isActionable: { actionable.contains($0) }
        )
    }

    @Test func headingsNameTheItemsAfterThem() throws {
        let sections = try sections("""
        views:
          - type: sections
            sections:
              - cards:
                  - {type: heading, heading: Lights}
                  - {type: tile, entity: light.ceiling}
                  - {type: heading, heading: Doors}
                  - {type: tile, entity: lock.door, name: Front door}
        """)
        #expect(sections.map(\.title) == ["Lights", "Doors"])
        #expect(sections.map { $0.items.map(\.title) } == [["Ceiling"], ["Front door"]])
    }

    @Test func theFavoritesOfTheHomeAreNamedInTheCarToo() throws {
        let yaml = """
        views:
          - type: sections
            sections:
              - cards:
                  - type: heading
                    heading: Favorites
                    visibility: [{condition: screen, media_query: "(min-width: 871px)"}]
                  - {type: tile, entity: light.ceiling}
        """
        let home = try sections(yaml, page: .home(viewPath: "overview"))
        #expect(home.map(\.title) == ["Favorites"])
        // A dashboard of the user keeps to its conditions.
        let dashboard = try sections(yaml)
        #expect(dashboard.map(\.title) == [nil])
    }

    @Test func theHomeShowsOnlyItsFirstFavorites() throws {
        let yaml = """
        views:
          - type: sections
            sections:
              - cards:
                  - {type: heading, heading: Favorites, visibility: [{condition: view_columns, min: 2}]}
                  - {type: tile, entity: light.ceiling}
                  - {type: tile, entity: lock.door}
                  - {type: tile, entity: climate.home}
                  - {type: picture-entity, entity: camera.porch}
                  - {type: tile, entity: sensor.temperature}
              - cards:
                  - {type: heading, heading: Favorites}
                  - {type: tile, entity: light.ceiling}
                  - {type: tile, entity: lock.door}
                  - {type: tile, entity: climate.home}
                  - {type: tile, entity: camera.porch}
                  - {type: tile, entity: sensor.temperature}
        """
        let favorites = ["light.ceiling", "lock.door", "climate.home", "camera.porch"]
        let all = favorites + ["sensor.temperature"]
        #expect(CarPlayDashboardContentBuilder.maximumFavorites == favorites.count)
        let home = try sections(yaml, page: .home(viewPath: "overview"))
        // A floor can have the same name as the favorites, and keeps all its areas.
        #expect(home.map(\.title) == ["Favorites", "Favorites"])
        #expect(home.map { $0.items.map(\.entityId) } == [favorites, all])
        // Only the overview is cut short, and a dashboard of the user's own shows all there is on it.
        let area = try sections(yaml, page: .home(viewPath: "areas-kitchen"))
        #expect(area.map { $0.items.map(\.entityId) } == [all, all])
        let dashboard = try sections(yaml)
        #expect(dashboard.map { $0.items.map(\.entityId) } == [all, all])
    }

    @Test func whatACarCannotShowIsLeftOutWithItsHeading() throws {
        let sections = try sections("""
        views:
          - cards:
              - {type: heading, heading: Map}
              - {type: map, entities: [person.me]}
              - {type: markdown, content: Hello}
              - {type: "custom:mushroom-card"}
              - {type: tile, entity: light.gone}
        """)
        #expect(sections.isEmpty)
    }

    @Test func conditionsDecideWhatIsShown() throws {
        let sections = try sections("""
        views:
          - cards:
              - type: conditional
                conditions: [{condition: state, entity: light.ceiling, state: "off"}]
                card: {type: tile, entity: light.ceiling}
              - type: conditional
                conditions: [{condition: state, entity: light.ceiling, state: "on"}]
                card: {type: tile, entity: climate.home}
              - type: tile
                entity: lock.door
                visibility: [{condition: state, entity: light.ceiling, state: "on"}]
        """)
        #expect(sections.flatMap(\.items).map(\.entityId) == ["climate.home", "lock.door"])
    }

    @Test func selectingAnEntityControlsItInsteadOfOpeningDetails() throws {
        let items = try sections("""
        views:
          - cards:
              - type: entities
                title: Home
                entities: [light.ceiling, climate.home, sensor.temperature]
        """)
        #expect(items.map(\.title) == ["Home"])
        #expect(items.flatMap(\.items).map(\.selection) == [.mainAction, .controls, .none])
    }

    @Test func configuredActionsKeepTheirConfirmation() throws {
        let items = try sections("""
        views:
          - cards:
              - type: tile
                entity: light.ceiling
                tap_action: {action: perform-action, perform_action: script.leave, confirmation: true}
              - {type: tile, entity: lock.door, tap_action: {action: none}}
              - {type: tile, entity: lock.door, tap_action: {action: navigate, navigation_path: garage}}
        """).flatMap(\.items)
        try #require(items.count == 3)
        #expect(items[0].selection == .perform(HADashboardServiceCall(domain: "script", service: "leave")))
        #expect(items[0].question?.isEmpty == false)
        #expect(items[1].selection == .none)
        #expect(items[2].selection == .page(.dashboard(urlPath: "dashboard-car", viewPath: "garage")))
        #expect(items[2].opensScreen)
        #expect(Set(items.map(\.id)).count == 3)
    }

    @Test func anAreaSaysItsTemperatureAndOpensItsPage() throws {
        let items = try sections("""
        views:
          - cards:
              - type: area
                area: kitchen
                display_type: compact
                sensor_classes: [temperature]
                tap_action: {action: navigate, navigation_path: /home/areas-kitchen}
        """).flatMap(\.items)
        #expect(items.map(\.title) == ["Kitchen"])
        #expect(items.first?.subtitle?.contains("21") == true)
        #expect(items.first?.selection == .page(.home(viewPath: "areas-kitchen")))
    }

    @Test func summariesWithNothingToControlAreLeftOut() throws {
        let yaml = """
        views:
          - cards:
              - {type: heading, heading: Summaries}
              - {type: home-summary, summary: light, tap_action: {action: navigate, navigation_path: /light}}
              - {type: home-summary, summary: energy, tap_action: {action: navigate, navigation_path: /energy}}
              - {type: tile, entity: weather.home}
        """
        let home = CarPlayDashboardPage.home(viewPath: "overview")
        let items = try sections(yaml, page: home, actionable: [.light]).flatMap(\.items)
        #expect(items.map(\.selection) == [.page(.home(viewPath: "light"))])
        let withoutActionable = try sections(yaml, page: home)
        #expect(withoutActionable.isEmpty)
        // On a dashboard of the user's own, the weather is there because they put it there.
        let own = try sections(yaml).flatMap(\.items)
        #expect(own.map(\.entityId) == ["weather.home"])
    }

    @Test func onlySummariesOfEntitiesTheCarControlsAreActionable() {
        func summaries(_ entityIds: String...) -> Set<HomeSummary> {
            CarPlayDashboardSession.actionableSummaries(in: HomeAssistantSnapshot(
                states: entityIds.map { DashboardEntityState(entityId: $0, state: "on", attributes: [:]) },
                entities: entityIds.map { DashboardEntityRegistryEntry(entityId: $0) }
            ))
        }
        #expect(summaries("light.a", "media_player.b", "binary_sensor.c") == [.light])
        #expect(summaries("camera.a") == [.security, .alerts])
        #expect(summaries("lock.a", "climate.b") == [.security, .alerts, .climate])
    }

    /// Rows are redrawn when their items differ, and CarPlay falls behind when every row is sent
    /// again each second: the same states have to give equal items, colours included.
    @Test func theSameStatesGiveTheSameItems() throws {
        let yaml = """
        views:
          - cards:
              - {type: tile, entity: light.ceiling}
              - {type: tile, entity: lock.door, color: red}
              - {type: tile, entity: sensor.temperature}
              - {type: area, area: kitchen, tap_action: {action: navigate, navigation_path: /home/areas-kitchen}}
        """
        let first = try sections(yaml).flatMap(\.items)
        let second = try sections(yaml).flatMap(\.items)
        try #require(first.count == 4)
        for (first, second) in zip(first, second) {
            #expect(first == second)
        }
    }

    @available(iOS 26.4, *)
    @Test func aCameraPlaysWhateverCardItIsOn() throws {
        let items = try sections("""
        views:
          - cards:
              - {type: tile, entity: light.ceiling}
              - {type: tile, entity: camera.porch}
              - {type: picture-entity, entity: camera.porch}
              - {type: tile, entity: lock.door}
        """).flatMap(\.items)
        let porch = CarPlayCamera(serverId: "server", entityId: "camera.porch", name: "Porch", isAvailable: true)
        #expect(items.map(\.camera) == [nil, porch, porch, nil])

        let rows = CarPlayDashboardRows.rows(of: items, maximumRowSize: 8)
        #expect(rows.map { $0.map(\.entityId) } == [
            ["light.ceiling", "lock.door"],
            ["camera.porch", "camera.porch"],
        ])
    }

    @Test func theTilesOfASectionAreOneRowUpToWhatCarPlayShows() throws {
        let tiles = Array(repeating: "      - {type: tile, entity: light.ceiling}", count: 10).joined(separator: "\n")
        let items = try sections("views:\n  - cards:\n" + tiles).flatMap(\.items)
        #expect(CarPlayDashboardRows.rows(of: items, maximumRowSize: 10).map(\.count) == [10])
        #expect(CarPlayDashboardRows.rows(of: items, maximumRowSize: 8).map(\.count) == [8, 2])
        #expect(CarPlayDashboardRows.rows(of: [], maximumRowSize: 8).isEmpty)
    }

    @Test func everyCardAboutEntitiesIsShownAsThoseEntities() throws {
        let types = [
            "entity", "sensor", "gauge", "light", "thermostat", "humidifier", "weather-forecast", "media-control",
            "alarm-panel", "plant-status", "alert", "picture-entity",
        ]
        let cards = types.map { "      - {type: \($0), entity: light.ceiling}" }.joined(separator: "\n")
        let items = try sections("views:\n  - cards:\n" + cards).flatMap(\.items)
        #expect(items.map(\.entityId) == types.map { _ in "light.ceiling" })
    }

    @Test func cardsOfSeveralEntitiesAreGroupsOfThem() throws {
        let sections = try sections("""
        views:
          - badges: [{type: entity, entity: sensor.temperature}, {type: shortcut}]
            cards:
              - {type: glance, title: Glance, entities: [light.ceiling, lock.door]}
              - {type: toggle-group, title: Toggles, entities: [light.ceiling]}
              - {type: picture-glance, title: Picture, camera_image: camera.porch, entities: [lock.door]}
              - {type: history-graph, title: History, entities: [sensor.temperature]}
              - {type: statistic, entity: sensor.temperature}
              - type: vertical-stack
                title: Stack
                cards: [{type: tile, entity: light.ceiling}]
        """)
        #expect(sections.map(\.title) == [nil, "Glance", "Toggles", "Picture", "History", "Stack"])
        #expect(sections.map { $0.items.map(\.entityId) } == [
            ["sensor.temperature"],
            ["light.ceiling", "lock.door"],
            ["light.ceiling"],
            ["camera.porch", "lock.door"],
            ["sensor.temperature", "sensor.temperature"],
            ["light.ceiling"],
        ])
    }

    @Test func rowsOfAnEntitiesCardAreReadOneByOne() throws {
        let sections = try sections("""
        views:
          - cards:
              - type: entities
                entities:
                  - type: section
                    label: Lights
                  - light.ceiling
                  - type: divider
                  - type: buttons
                    entities: [lock.door]
                  - type: conditional
                    conditions: [{entity: light.ceiling, state: "on"}]
                    row: {entity: climate.home}
                  - type: conditional
                    conditions: [{entity: light.ceiling, state: "off"}]
                    row: {entity: lock.door}
                  - type: button
                    name: Leave
                    icon: mdi:car
                    tap_action: {action: perform-action, perform_action: script.leave}
                  - type: button
                    entity: light.ceiling
                    tap_action: {action: toggle}
                  - type: button
                    name: Nothing
                  - type: perform-action
                    name: Run
                    action: script.leave
        """)
        #expect(sections.map(\.title) == ["Lights"])
        #expect(sections.flatMap(\.items).map(\.title) == [
            "Ceiling", "Door", "Heating", "Leave", "Ceiling", "Run",
        ])
    }

    @Test func buttonsAndShortcutsAreShownWhenTheyLeadSomewhere() throws {
        let items = try sections("""
        views:
          - cards:
              - {type: button, entity: light.ceiling}
              - {type: button, name: Garage, tap_action: {action: navigate, navigation_path: garage}}
              - {type: button, tap_action: {action: navigate, navigation_path: garage}}
              - {type: button, name: Web, tap_action: {action: url, url_path: "https://example.com"}}
              - {type: shortcut, label: Garage, description: Doors, tap_action: {action: navigate, navigation_path: garage}}
              - {type: shortcut, description: Doors, tap_action: {action: navigate, navigation_path: garage}}
              - {type: shortcut, tap_action: {action: navigate, navigation_path: garage}}
              - {type: shortcut, label: Settings, tap_action: {action: navigate, navigation_path: /config}}
        """).flatMap(\.items)
        #expect(items.map(\.title) == ["Ceiling", "Garage", "Garage", "Doors"])
        #expect(items.map(\.subtitle).last == .some(nil))
        #expect(items.first?.selection == .mainAction)
    }

    @Test func nestedAndHiddenSectionsAreFollowed() throws {
        let sections = try sections("""
        views:
          - type: sections
            sections:
              - cards: [{type: tile, entity: light.ceiling}]
                sections:
                  - cards: [{type: tile, entity: lock.door}]
              - disabled: true
                cards: [{type: tile, entity: light.ceiling}]
              - visibility: [{condition: state, entity: light.ceiling, state: "off"}]
                cards: [{type: tile, entity: light.ceiling}]
        """)
        #expect(sections.map { $0.items.map(\.entityId) } == [["light.ceiling"], ["lock.door"]])
    }

    @Test func anAreaSaysTheReadingsItsCardAsksFor() throws {
        let items = try sections("""
        views:
          - cards:
              - {type: area, area: kitchen, sensor_classes: [humidity, pressure], name: Cuisine}
              - {type: area, area: nowhere}
              - {type: tile, entity: lock.door, tap_action: {action: more-info, entity: light.ceiling}}
              - {type: tile, entity: light.ceiling, tap_action: {action: toggle, confirmation: true}}
        """).flatMap(\.items)
        #expect(items.map(\.title) == ["Cuisine", "Door", "Ceiling"])
        #expect(items.map(\.subtitle).first == .some(nil))
        #expect(items[1].selection == .none)
        #expect(items[2].selection == .mainAction)
        #expect(items[2].question != nil)
    }

    @Test func coloursComeFromTheCardTheLightAndTheTheme() {
        func color(
            _ name: String? = nil,
            isActive: Bool = true,
            rgb: [Double]? = nil,
            variables: [String] = []
        ) -> UIColor {
            CarPlayDashboardColor.color(DashboardEntityColor(
                configuredName: name, isActive: isActive, lightRGB: rgb, themeVariables: variables, fallback: .inactive
            )).resolvedColor(with: .current)
        }
        let inactive = color()
        #expect(color("red") != inactive)
        #expect(color("red", isActive: false) == inactive)
        #expect(color(rgb: [255, 0, 0]) == UIColor(red: 1, green: 0, blue: 0, alpha: 1))
        #expect(color(variables: ["--nothing", "--state-icon-color"]) != inactive)
    }

    /// What a card asks before its action is asked whatever the car makes of that action.
    @Test func aConfirmationIsKeptForEveryKindOfAction() throws {
        let items = try sections("""
        views:
          - cards:
              - {type: tile, entity: light.ceiling, tap_action: {action: more-info, confirmation: {text: Sure?}}}
              - {type: tile, entity: climate.home, tap_action: {action: more-info, confirmation: {text: Sure?}}}
              - type: tile
                entity: lock.door
                tap_action: {action: navigate, navigation_path: garage, confirmation: {text: Sure?}}
              - {type: tile, entity: lock.door, tap_action: {action: toggle, confirmation: {text: Sure?}}}
              - {type: tile, entity: lock.door, tap_action: {action: url, url_path: /a, confirmation: {text: Sure?}}}
        """).flatMap(\.items)
        #expect(items.map(\.question) == ["Sure?", "Sure?", "Sure?", "Sure?", nil])
        #expect(items.map(\.selection) == [
            .mainAction,
            .controls,
            .page(.dashboard(urlPath: "dashboard-car", viewPath: "garage")),
            .mainAction,
            .none,
        ])
    }

    @Test func hiddenBadgesAreLeftOutAndRepeatedEntitiesToldApart() throws {
        let sections = try sections("""
        views:
          - badges:
              - {type: entity, entity: sensor.temperature}
              - {type: entity, entity: sensor.temperature}
              - {type: entity, entity: lock.door, disabled: true}
              - type: entity
                entity: lock.door
                visibility: [{condition: state, entity: light.ceiling, state: "off"}]
            cards:
              - type: glance
                entities:
                  - light.ceiling
                  - {entity: light.ceiling, tap_action: {action: none}}
        """)
        #expect(sections.map { $0.items.map(\.entityId) } == [
            ["sensor.temperature", "sensor.temperature"],
            ["light.ceiling", "light.ceiling"],
        ])
        #expect(Set(sections.flatMap(\.items).map(\.id)).count == 4)
    }
}
