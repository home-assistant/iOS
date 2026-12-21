import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// What the dashboards of a server were last drawn from is kept on disk for the next launch.
struct NativeHomeCacheTests {
    private typealias Key = DashboardServerData.Key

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
        let others = ((try? FileManager.default.contentsOfDirectory(atPath: NativeHomeCache.directory.path)) ?? [])
            .filter { $0.hasPrefix("native-home-") && $0.hasSuffix(".json") }
            .map { String($0.dropFirst("native-home-".count).dropLast(".json".count)) }
            .filter { $0 != gone.replacingOccurrences(of: "/", with: "-") }
        NativeHomeCache.removeAll(except: others + [kept])

        #expect(NativeHomeCache.load(serverId: kept) != nil)
        #expect(NativeHomeCache.load(serverId: gone) == nil)
    }

    @Test func aCacheAnEarlierBuildKeptInTheAppsCachesMovesToTheAppGroup() throws {
        let serverId = "test/\(UUID().uuidString)"
        defer { NativeHomeCache.remove(serverId: serverId) }
        let legacy = try #require(NativeHomeCache.legacyDirectory)
            .appendingPathComponent(NativeHomeCache.fileName(serverId: serverId))
        let root: [String: Any] = ["responses": [DashboardServerData.Key.areas: []], "dashboards": [:], "states": []]
        try JSONSerialization.data(withJSONObject: root).write(to: legacy)

        #expect(NativeHomeCache.load(serverId: serverId)?.responses == [DashboardServerData.Key.areas: []])
        #expect(!FileManager.default.fileExists(atPath: legacy.path))
        #expect(FileManager.default.fileExists(
            atPath: NativeHomeCache.directory.appendingPathComponent(NativeHomeCache.fileName(serverId: serverId)).path
        ))
        let values = try NativeHomeCache.directory.resourceValues(forKeys: [.isExcludedFromBackupKey])
        #expect(values.isExcludedFromBackup == true)
    }

    @Test func aCacheAnEarlierBuildKeptIsDroppedWhenTheAppGroupHasOne() throws {
        let serverId = "test/\(UUID().uuidString)"
        defer { NativeHomeCache.remove(serverId: serverId) }
        NativeHomeCache(responses: [DashboardServerData.Key.areas: [["area_id": "kitchen"]]])
            .save(serverId: serverId)
        let legacy = try #require(NativeHomeCache.legacyDirectory)
            .appendingPathComponent(NativeHomeCache.fileName(serverId: serverId))
        let root: [String: Any] = ["responses": [DashboardServerData.Key.areas: []], "dashboards": [:], "states": []]
        try JSONSerialization.data(withJSONObject: root).write(to: legacy)

        // The app group's copy is the newer one: the earlier build's is dropped, not moved over it.
        #expect(
            NativeHomeCache.load(serverId: serverId)?.responses
                == [DashboardServerData.Key.areas: [["area_id": "kitchen"]]]
        )
        #expect(!FileManager.default.fileExists(atPath: legacy.path))
    }
}
