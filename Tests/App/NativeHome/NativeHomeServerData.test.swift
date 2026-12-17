import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// What the dashboards are generated from is the server's answers, read by name: the registries,
/// who is asking, and what they saved in the frontend.
struct NativeHomeServerDataTests {
    private typealias Key = NativeHomeServerData.Key

    private let server: [String: HADashboardValue] = [
        Key.config: [
            "components": ["light", "conversation"],
            "state": "RUNNING",
            "recovery_mode": false,
            "unit_system": ["temperature": "°C", "length": "km"],
            "time_zone": "Europe/Amsterdam",
        ],
        Key.user: ["id": "user-1", "name": "Bruno", "is_admin": true],
    ]

    private let registries: [String: HADashboardValue] = [
        Key.areas: [["area_id": "kitchen", "name": "Kitchen", "floor_id": "ground"]],
        Key.floors: [["floor_id": "ground", "name": "Ground", "level": 0]],
        Key.devices: [["id": "device-1", "name": "Hue bulb", "name_by_user": "Counter", "area_id": "kitchen"]],
        Key.entities: [
            "entity_categories": ["0": "config", "1": "diagnostic"],
            "entities": [
                ["ei": "light.counter", "di": "device-1", "pl": "hue", "hn": true, "tk": "bulb"],
                ["ei": "sensor.signal", "di": "device-1", "ec": "1", "hb": true, "dp": 1],
            ],
        ],
        Key.panels: [
            "lovelace": ["component_name": "lovelace", "title": "Rooms", "config": ["mode": "yaml"]],
            "garden": ["component_name": "lovelace", "title": "Garden"],
            "light": ["component_name": "light"],
            "energy": ["component_name": "energy"],
        ],
        Key.prediction: ["entities": ["light.counter"]],
        Key.systemData: [
            "home": ["favorite_entities": ["light.counter"], "hide_welcome_message": true],
            "security": ["alert_entities": ["lock.door"], "hidden": ["binary_sensor.smoke"]],
            "light": ["hidden": ["light.hidden"]],
        ],
        Key.platformIcons: ["hue": ["light": ["bulb": ["default": "mdi:lightbulb-group"]]]],
        Key.entityOrder: ["sensor.signal", "light.counter"],
        Key.locale: ["language": "nl", "number_format": "comma_decimal"],
        Key.translations: ["component.light.entity_component._.state.on": "Aan"],
    ]

    private func data() -> NativeHomeServerData {
        var data = NativeHomeServerData()
        data.applyServer(server)
        data.applyRegistries(registries)
        return data
    }

    @Test func theServerSaysWhatItRunsAndWhoIsAsking() {
        let data = data()

        #expect(data.components == ["light", "conversation"])
        #expect(data.isRunning)
        #expect(!data.isRecoveryMode)
        #expect(data.unitSystem == ["temperature": "°C", "length": "km"])
        #expect(data.timeZone == "Europe/Amsterdam")
        #expect(data.user == DashboardUser(id: "user-1", name: "Bruno", isAdmin: true))
    }

    @Test func aServerThatIsStartingOrRecoveringIsSaidToBe() {
        var data = NativeHomeServerData()
        data.applyServer([Key.config: ["state": "NOT_RUNNING", "recovery_mode": true]])

        #expect(!data.isRunning)
        #expect(data.isRecoveryMode)
        // No answer about the user leaves whoever was known.
        #expect(data.user == nil)
    }

    @Test func theRegistriesAreReadAsTheServerSendsThem() {
        let data = data()

        #expect(data.areas == [DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground")])
        #expect(data.floors == [DashboardFloor(floorId: "ground", name: "Ground", level: 0)])
        #expect(data.devices == [
            DashboardDevice(id: "device-1", name: "Hue bulb", nameByUser: "Counter", areaId: "kitchen"),
        ])
        #expect(data.entityRegistry == [
            DashboardEntityRegistryEntry(
                entityId: "light.counter",
                deviceId: "device-1",
                platform: "hue",
                hasEntityName: true,
                translationKey: "bulb"
            ),
            DashboardEntityRegistryEntry(
                entityId: "sensor.signal",
                deviceId: "device-1",
                entityCategory: "diagnostic",
                isHidden: true,
                displayPrecision: 1
            ),
        ])
        #expect(data.entityOrder == ["sensor.signal", "light.counter"])
        #expect(data.predictedCommonControls == ["light.counter"])
        #expect(data.platformIcons?["hue"]?["light"]?["bulb"]?["default"]?.stringValue == "mdi:lightbulb-group")
    }

    @Test func theUsersDashboardsAreThePanelsThatAreDashboards() {
        let data = data()

        #expect(data.panels == ["lovelace", "garden", "light", "energy"])
        #expect(data.dashboardTitles == ["lovelace": "Rooms", "garden": "Garden"])
        // One with no mode named is kept on the server.
        #expect(data.dashboardModes == ["lovelace": "yaml", "garden": "storage"])
    }

    @Test func theWordingIsTheUsersAndTheServers() {
        let wording = data().wording(fallbackLanguage: "en")

        #expect(wording == DashboardWording(
            userData: ["language": "nl", "number_format": "comma_decimal"],
            fallbackLanguage: "en",
            translations: ["component.light.entity_component._.state.on": "Aan"],
            timeZone: "Europe/Amsterdam",
            unitSystem: ["temperature": "°C", "length": "km"]
        ))
    }

    @Test func whatTheNextAnswerLeavesOutIsKept() {
        var data = data()
        data.applyRegistries([Key.areas: []])

        // The registries are what the answer says, the settings read once stay.
        #expect(data.areas.isEmpty)
        #expect(data.entityRegistry.isEmpty)
        #expect(data.entityOrder == ["sensor.signal", "light.counter"])
        #expect(data.platformIcons != nil)
        #expect(data.locale == ["language": "nl", "number_format": "comma_decimal"])
        #expect(data.translations == ["component.light.entity_component._.state.on": "Aan"])
    }

    @Test func theHomeStrategyIsGivenWhatTheUserSavedInTheFrontend() {
        let options = data().strategyOptions

        #expect(options == [
            "type": "home",
            "home_panel": true,
            "favorite_entities": ["light.counter"],
            "hide_welcome_message": true,
            "hide_suggested_entities": .null,
            "shortcuts": .null,
            "alert_entities": ["lock.door"],
            "security_hidden_entities": ["binary_sensor.smoke"],
            "maintenance_hidden_entities": .null,
            "climate_hidden_entities": .null,
            "light_hidden_entities": ["light.hidden"],
        ])
    }

    @Test func aSavedSettingThatChangesIsAChangeAndTheSameOneIsNot() {
        var data = data()

        let same = data.setSystemData(["hidden": ["light.hidden"]], for: .light)
        #expect(!same)
        let emptied = data.setSystemData(["hidden": []], for: .light)
        #expect(emptied)
        #expect(data.systemData(.light) == ["hidden": []])
        let removed = data.setSystemData(nil, for: .light)
        #expect(removed)
        #expect(data.systemData(.light) == nil)
    }

    @Test func theSnapshotHasTheStatesWithOnlyWhatStrategiesRead() throws {
        let light = try HAEntity(
            entityId: "light.counter",
            state: "on",
            lastChanged: Date(timeIntervalSince1970: 10),
            lastUpdated: Date(timeIntervalSince1970: 20),
            attributes: [
                "friendly_name": "Counter",
                "brightness": 180,
                "supported_color_modes": ["brightness"],
                "supported_features": 4,
            ],
            context: .init(id: "light.counter", userId: nil, parentId: nil)
        )

        let snapshot = data().snapshot(states: [light])

        #expect(snapshot.states == [
            "light.counter": DashboardEntityState(
                entityId: "light.counter",
                state: "on",
                attributes: ["supported_color_modes": ["brightness"], "supported_features": 4]
            ),
        ])
        #expect(snapshot.entityOrder == ["sensor.signal", "light.counter"])
        #expect(Set(snapshot.entities.keys) == ["light.counter", "sensor.signal"])
        #expect(snapshot.devices["device-1"]?.displayName == "Counter")
        #expect(snapshot.areas.map(\.areaId) == ["kitchen"])
        #expect(snapshot.floors.map(\.floorId) == ["ground"])
        #expect(snapshot.panels == ["lovelace", "garden", "light", "energy"])
        #expect(snapshot.components == ["light", "conversation"])
        #expect(snapshot.user?.isAdmin == true)
        #expect(snapshot.isRunning)
        #expect(snapshot.predictedCommonControls == ["light.counter"])
        // Where an entity is comes from its device when it names no area of its own.
        let context = snapshot.context(of: "light.counter")
        #expect(context.area?.areaId == "kitchen")
        #expect(context.floor?.floorId == "ground")
    }

    // MARK: - What is kept for the next launch

    @Test func whatIsSavedForAServerIsReadBackAsItWas() throws {
        let serverId = "test/\(UUID().uuidString)"
        defer { NativeHomeCache.remove(serverId: serverId) }
        #expect(NativeHomeCache.load(serverId: serverId) == nil)

        let light = try HAEntity(
            entityId: "light.counter",
            state: "on",
            lastChanged: Date(timeIntervalSince1970: 10),
            lastUpdated: Date(timeIntervalSince1970: 20),
            attributes: ["friendly_name": "Counter", "brightness": 180],
            context: .init(id: "light.counter", userId: nil, parentId: nil)
        )
        let dashboard: HADashboardValue = ["views": [["title": "Rooms", "cards": []]]]
        NativeHomeCache(responses: registries, dashboards: ["lovelace": dashboard], entities: [light])
            .save(serverId: serverId)

        let saved = try #require(NativeHomeCache.load(serverId: serverId))
        #expect(saved.responses == registries)
        #expect(saved.dashboards == ["lovelace": dashboard])
        let entity = try #require(saved.entities.first)
        #expect(saved.entities.count == 1)
        #expect(entity.entityId == "light.counter")
        #expect(entity.state == "on")
        #expect(entity.lastChanged == Date(timeIntervalSince1970: 10))
        #expect(entity.lastUpdated == Date(timeIntervalSince1970: 20))
        #expect(entity.attributes.dictionary["friendly_name"] as? String == "Counter")
        #expect(entity.attributes.dictionary["brightness"] as? Int == 180)
    }

    @Test func aServerThatIsGoneLeavesNothingBehind() {
        let kept = "test/\(UUID().uuidString)"
        let gone = "test/\(UUID().uuidString)"
        defer { NativeHomeCache.remove(serverId: kept) }
        NativeHomeCache(responses: registries).save(serverId: kept)
        NativeHomeCache(responses: registries).save(serverId: gone)

        // The test runs inside the app: what the app itself saved is named too, so that it stays.
        let caches = FileManager.default.urls(for: .cachesDirectory, in: .userDomainMask).first
        let others = ((try? caches.map { try FileManager.default.contentsOfDirectory(atPath: $0.path) }) ?? [])
            .filter { $0.hasPrefix("native-home-") && $0.hasSuffix(".json") }
            .map { String($0.dropFirst("native-home-".count).dropLast(".json".count)) }
            .filter { $0 != gone.replacingOccurrences(of: "/", with: "-") }
        NativeHomeCache.removeAll(except: others + [kept])

        #expect(NativeHomeCache.load(serverId: kept) != nil)
        #expect(NativeHomeCache.load(serverId: gone) == nil)
    }
}
