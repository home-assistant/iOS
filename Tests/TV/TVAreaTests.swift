import Foundation
@testable import Shared
import Testing
@testable import TVApp

@MainActor
struct TVAreaTests {
    private let floors = [
        DashboardFloor(floorId: "first", name: "First floor"),
        DashboardFloor(floorId: "attic", name: "Attic"),
        DashboardFloor(floorId: "ground", name: "Ground floor"),
    ]
    private let areas = [
        DashboardArea(areaId: "garden", name: "Garden"),
        DashboardArea(areaId: "kitchen", name: "Kitchen", floorId: "ground"),
        DashboardArea(areaId: "bedroom", name: "Bedroom", floorId: "first"),
        DashboardArea(areaId: "living", name: "Living room", floorId: "ground"),
    ]

    private func defaults() throws -> UserDefaults {
        try #require(UserDefaults(suiteName: "TVAreaTests-\(UUID().uuidString)"))
    }

    private func model(_ defaults: UserDefaults) throws -> TVHomeModel {
        let servers = ServerManager(defaults: defaults, makeTokenStore: { _ in HAInMemoryTokenStore() })
        let server = servers.add(
            ServerInfo(name: "Demo", urls: [], clientID: "client"),
            token: HATokenInfo(accessToken: "", refreshToken: "", expiration: .distantFuture)
        )
        return TVHomeModel(server: server, defaults: defaults)
    }

    // MARK: - The order

    @Test func areasAreInTheOrderOfHomeAssistant() {
        let groups = TVAreaGroup.groups(floors: floors, areas: areas)
        #expect(groups.map(\.name) == ["First floor", "Ground floor", nil])
        #expect(groups.map { $0.areas.map(\.areaId) } == [["bedroom"], ["kitchen", "living"], ["garden"]])
    }

    @Test func aHomeWithNoFloorsHasOneGroup() {
        let groups = TVAreaGroup.groups(floors: [], areas: areas)
        #expect(groups.map { $0.areas.map(\.areaId) } == [["garden", "kitchen", "bedroom", "living"]])
    }

    // MARK: - The choice

    @Test func theChoiceIsKeptForEachServer() throws {
        let defaults = try defaults()
        let store = TVAreaStore(serverId: "a", defaults: defaults)
        #expect(store.choice == nil)
        store.save(.area(id: "kitchen"))
        #expect(store.choice == .area(id: "kitchen"))
        #expect(TVAreaStore(serverId: "b", defaults: defaults).choice == nil)
    }

    /// Being in none is an answer: it is not asked again.
    @Test func noneIsNotTheSameAsNotAsked() throws {
        let store = try TVAreaStore(serverId: "a", defaults: defaults())
        store.save(.none)
        #expect(store.choice == TVAreaStore.Choice.none)
        store.remove()
        #expect(store.choice == nil)
    }

    @Test func theModelKnowsItsArea() throws {
        let defaults = try defaults()
        let model = try model(defaults)
        model.updateAreas(floors: floors, areas: areas)
        #expect(model.area == nil)
        model.chooseArea("living")
        #expect(model.area?.name == "Living room")
        #expect(
            TVAreaStore(serverId: model.server.identifier.rawValue, defaults: defaults)
                .choice == .area(id: "living")
        )
        model.chooseArea(nil)
        #expect(model.area == nil)
        #expect(model.areaChoice == TVAreaStore.Choice.none)
    }

    @Test func anAreaThatIsGoneIsNone() throws {
        let model = try model(defaults())
        model.updateAreas(floors: floors, areas: areas)
        model.chooseArea("garden")
        model.updateAreas(floors: floors, areas: areas.filter { $0.areaId != "garden" })
        #expect(model.area == nil)
        #expect(model.currentAreaChoice == TVAreaStore.Choice.none)
    }

    // MARK: - The question

    /// Not over the connecting screen, nor over a home from the last launch.
    @Test func isAskedOnceTheHomeIsThere() async throws {
        let model = try model(defaults())
        model.updateAreas(floors: floors, areas: areas)
        #expect(!model.asksForArea)

        let serverId = model.server.identifier.rawValue
        TVHomeCache.save(home, serverId: serverId)
        await model.restore()
        #expect(model.isStale)
        #expect(model.areaGroups.flatMap(\.areas).map(\.areaId) == ["kitchen"])
        #expect(!model.asksForArea)

        model.showCurrent()
        #expect(model.asksForArea)
        #expect(model.currentAreaChoice == nil)
        TVHomeCache.remove(serverId: serverId)
    }

    @Test(arguments: ["kitchen", nil]) func isNotAskedAgain(areaId: String?) async throws {
        let defaults = try defaults()
        let first = try model(defaults)
        let serverId = first.server.identifier.rawValue
        first.chooseArea(areaId)

        TVHomeCache.save(home, serverId: serverId)
        let second = TVHomeModel(server: first.server, defaults: defaults)
        await second.restore()
        second.showCurrent()
        #expect(second.status == .ready)
        #expect(!second.asksForArea)
        #expect(second.area?.areaId == areaId)
        #expect(second.currentAreaChoice == areaId.map { .area(id: $0) } ?? TVAreaStore.Choice.none)
        TVHomeCache.remove(serverId: serverId)
    }

    private var home: DashboardCacheContents {
        DashboardCacheContents(
            responses: [
                DashboardServerData.Key.areas: .array([.object([
                    "area_id": .string("kitchen"),
                    "name": .string("Kitchen"),
                ])]),
            ],
            dashboards: [:],
            entities: []
        )
    }
}
