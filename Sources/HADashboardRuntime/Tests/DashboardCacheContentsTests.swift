import Foundation
@testable import HADashboardRuntime
import HAKit
import Testing

/// What is kept for the next launch reads back as it was written, whoever reads it.
struct DashboardCacheContentsTests {
    private typealias Key = DashboardServerData.Key

    @Test func whatIsWrittenIsReadBackAsItWas() throws {
        let light = try HAEntity(
            entityId: "light.counter",
            state: "on",
            lastChanged: Date(timeIntervalSince1970: 10),
            lastUpdated: Date(timeIntervalSince1970: 20),
            attributes: ["friendly_name": "Counter", "brightness": 180],
            context: .init(id: "light.counter", userId: nil, parentId: nil)
        )
        // An attribute that is not JSON leaves its entity without attributes, not the file unwritten.
        let odd = try HAEntity(
            entityId: "sensor.odd",
            state: "1",
            lastChanged: Date(timeIntervalSince1970: 30),
            lastUpdated: Date(timeIntervalSince1970: 40),
            attributes: ["when": Date()],
            context: .init(id: "sensor.odd", userId: nil, parentId: nil)
        )
        let responses: [String: HADashboardValue] = [Key.areas: [["area_id": "kitchen", "name": "Kitchen"]]]
        let dashboards: [String: HADashboardValue] = ["lovelace": ["views": [["title": "Rooms"]]]]
        let data = try #require(
            DashboardCacheContents(responses: responses, dashboards: dashboards, entities: [light, odd]).data()
        )

        let read = try #require(DashboardCacheContents(data: data))
        #expect(read.responses == responses)
        #expect(read.dashboards == dashboards)
        #expect(read.entities.map(\.entityId) == ["light.counter", "sensor.odd"])
        let entity = try #require(read.entities.first)
        #expect(entity.state == "on")
        #expect(entity.lastChanged == Date(timeIntervalSince1970: 10))
        #expect(entity.lastUpdated == Date(timeIntervalSince1970: 20))
        #expect(entity.attributes.dictionary["brightness"] as? Int == 180)
        #expect(read.entities.last?.attributes.dictionary.isEmpty == true)
    }

    @Test func aFileWithoutAnswersIsNoCache() throws {
        #expect(DashboardCacheContents(data: Data("nonsense".utf8)) == nil)
        let empty = try #require(DashboardCacheContents().data())
        #expect(DashboardCacheContents(data: empty) == nil)
    }
}
