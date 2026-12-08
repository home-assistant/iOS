@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The Entities menu as it is laid out from the cached tree: a placeholder without servers or areas, the
/// floors of a single server inline and a submenu per server when there are several, then areas, devices
/// with the outlets that hang off them, and each device's entities grouped by domain. The menu bar builds
/// every level's items on demand, so each level is laid out on its own here. Choosing an entity opens it.
///
/// `.sharedState`: the cache loads from the process-wide `Current`, and choosing an entity goes through the
/// app's scene manager.
@Suite(.sharedState)
@MainActor
struct MainWindowGroupCommandsMenuTests {
    private typealias Commands = MainWindowGroupCommands

    private let lamp = Commands.AreasCommandDevice(
        id: "lamp",
        name: "Arc lamp",
        domains: [.init(id: "light", name: "Light", entities: [.init(entityId: "light.arc", name: "Arc")])],
        children: []
    )

    private var strip: Commands.AreasCommandDevice {
        Commands.AreasCommandDevice(
            id: "strip",
            name: "Power strip",
            domains: [],
            children: [.init(
                id: "outlet",
                name: "Outlet 1",
                domains: [.init(id: "switch", name: "Switch", entities: [
                    .init(entityId: "switch.kettle", name: "Kettle"),
                ])],
                children: []
            )]
        )
    }

    private func server(id: String, floors: [Commands.AreasCommandFloor]) -> Commands.AreasCommandServer {
        .init(id: id, name: "Server \(id)", floors: floors)
    }

    private func labels(of view: some View) async -> [String] {
        let driver = await SwiftUIScreenDriver.show(
            VStack { view },
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }
        return await driver.accessibilityLabels()
    }

    @Test func eachServersFloorsAreListedOnceLoaded() async throws {
        let database = try SettingsTestDatabase.make()
        Current.database = { database }
        let servers = FakeServerManager.loopback(1)
        Current.servers = servers
        let dataSource = Commands.DataSource(notificationCenter: NotificationCenter(), showsEntitiesMenu: true)
        let commands = Commands(dataSource: dataSource)

        let empty = await labels(of: commands.areasCommandMenu)
        #expect(empty.contains(L10n.MainWindowGroupCommands.Areas.empty))

        let deadline = Date().addingTimeInterval(30)
        while dataSource.servers.isEmpty, Date() < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        // A single server with nothing in it says so straight away.
        let single = await labels(of: commands.areasCommandMenu)
        #expect(single.contains(L10n.MainWindowGroupCommands.Areas.empty))

        servers.addLoopback()
        let reloaded = Commands.DataSource(notificationCenter: NotificationCenter(), showsEntitiesMenu: true)
        while reloaded.servers.count < 2, Date() < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        let several = await labels(of: Commands(dataSource: reloaded).areasCommandMenu)
        #expect(servers.all.allSatisfy { several.contains($0.info.name) })
    }

    @Test func aServersFloorsAreListed() async {
        let commands = Commands(dataSource: Commands.DataSource(showsEntitiesMenu: false))
        let floors = [
            Commands.AreasCommandFloor(id: "ground", name: "Ground floor", areas: [
                .init(id: "kitchen", name: "Kitchen", floorId: "ground", floorName: "Ground floor", devices: [lamp]),
            ]),
        ]

        let listed = await labels(of: commands.areaMenus(for: server(id: "home", floors: floors)))
        let empty = await labels(of: commands.areaMenus(for: server(id: "home", floors: [])))

        #expect(listed.contains("Ground floor"))
        #expect(empty.contains(L10n.MainWindowGroupCommands.Areas.empty))
    }

    @Test func anAreasDevicesAreListed() async {
        let commands = Commands(dataSource: Commands.DataSource(showsEntitiesMenu: false))
        let home = server(id: "home", floors: [])
        let area = Commands.AreasCommandArea(
            id: "living_room",
            name: "Living room",
            floorId: nil,
            floorName: nil,
            devices: [lamp, strip]
        )
        let emptyArea = Commands.AreasCommandArea(id: "attic", name: "Attic", floorId: nil, floorName: nil, devices: [])

        let listed = await labels(of: commands.deviceMenus(for: area, server: home))
        let empty = await labels(of: commands.deviceMenus(for: emptyArea, server: home))

        #expect(listed.contains("Arc lamp"))
        #expect(listed.contains("Power strip"))
        #expect(empty.contains(L10n.MainWindowGroupCommands.Entities.empty))
    }

    @Test func aDevicesEntitiesAreGroupedByDomain() async {
        let commands = Commands(dataSource: Commands.DataSource(showsEntitiesMenu: false))

        let listed = await labels(of: commands.domainSections(for: lamp, server: server(id: "home", floors: [])))

        #expect(listed.contains("Light"))
        #expect(listed.contains("Arc"))
    }

    @Test func choosingAnEntityOpensIt() async throws {
        let servers = FakeServerManager.loopback(1)
        Current.servers = servers
        let coordinator = MockAppCoordinator()
        let previousCoordinator = Current.sceneManager.appCoordinator.value
        Current.sceneManager.registerAppCoordinator(coordinator)
        defer {
            if let previousCoordinator {
                Current.sceneManager.registerAppCoordinator(previousCoordinator)
            }
        }
        let commands = Commands(dataSource: Commands.DataSource(showsEntitiesMenu: false))

        commands.openEntity("light.arc", serverId: servers.all[0].identifier.rawValue)

        let deadline = Date().addingTimeInterval(30)
        while coordinator.openedDeeplinks.isEmpty, Date() < deadline {
            try await Task.sleep(for: .milliseconds(10))
        }
        #expect(coordinator.openedDeeplinks.first?.urlString.contains("light.arc") == true)
        withExtendedLifetime(coordinator) {}
    }
}
