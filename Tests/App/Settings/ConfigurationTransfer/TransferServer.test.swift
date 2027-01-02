import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Shared state: swaps `Current.servers`.
@Suite(.sharedState)
struct TransferServerTests {
    /// The same Home Assistant is matched by its instance ID, whatever each device calls it, in every
    /// place an export names a server.
    @Test func referencesFollowTheInstanceID() throws {
        let file = try exportFile(servers: [
            .init(identifier: "phone-a", instanceID: "home"),
            .init(identifier: "phone-a-cabin", instanceID: "cabin"),
        ])

        let imported = try importFile(file, on: ["phone-b-office": "office", "phone-b": "home"])

        #expect(imported.item.serverId == "phone-b")
        #expect(imported.item.action == .runScript("phone-b", "script.movie"))
        #expect(imported.item.tapAction == .assist("phone-b", "pipeline", true))
        #expect(imported.serverIdentifier == "phone-b")
        #expect(imported.menuItemTemplateServerId == "phone-b")
        #expect(imported.tabs == [
            .quickAccess,
            .dashboard(.init(serverId: nil, path: "home")),
            .dashboard(.init(serverId: "phone-b", path: "kitchen")),
        ])
    }

    /// Text that happens to read like the identifier is not a reference to the server.
    @Test func otherTextIsKept() throws {
        let area = MagicItem(id: "historic", serverId: "historic", type: .area, displayText: "historic")
        let file = try exportFile(servers: [.init(identifier: "historic", instanceID: "home")], item: area)

        let imported = try importFile(file, on: ["phone-b": "home"])

        #expect(imported.item.serverId == "phone-b")
        #expect(imported.item.id == "historic")
        #expect(imported.item.displayText == "historic")
    }

    /// Home Assistant before 2026.10 reports no instance ID; a single server on both sides is the same.
    @Test(arguments: [nil, "home"] as [String?])
    func theOnlyServerMatchesWithoutAnInstanceID(localInstanceID: String?) throws {
        let file = try exportFile(servers: [.init(identifier: "phone-a", instanceID: nil)])

        let imported = try importFile(file, on: ["phone-b": localInstanceID])

        #expect(imported.item.serverId == "phone-b")
    }

    /// Without a single server it can be, the identifier stays as it is.
    @Test(arguments: [
        ["phone-b": "another-home"],
        ["phone-b": nil, "phone-b-cabin": nil],
        ["phone-b": "home", "phone-b-restored-copy": "home"],
        ["phone-a": "home", "phone-b": "home"],
        ["phone-a": nil, "phone-b": "home"],
        [:],
    ] as [[String: String?]])
    func identifiersStayWithoutAMatch(servers: [String: String?]) throws {
        let file = try exportFile(servers: [.init(identifier: "phone-a", instanceID: "home")])

        let imported = try importFile(file, on: servers)

        #expect(imported.item.serverId == "phone-a")
    }

    /// Two devices can use one identifier for different servers, as `historic` is on every install
    /// that had a server before the app supported several.
    @Test func anIdentifierOfAnotherInstanceIsNotReused() throws {
        let file = try exportFile(servers: [.init(identifier: "phone-a", instanceID: "home")])

        let matched = try importFile(file, on: ["phone-a": "cabin", "phone-b": "home"])
        let unmatched = try importFile(file, on: ["phone-a": "cabin"])

        #expect(matched.item.serverId == "phone-b")
        #expect(unmatched.item.serverId != "phone-a")
    }

    /// Files exported before servers were listed are left as they are.
    @Test func aFileWithoutServersIsUntouched() throws {
        let file = try exportFile(servers: nil)

        let imported = try importFile(file, on: ["phone-b": nil])

        #expect(imported.item.serverId == "phone-a")
    }

    private struct File: Codable {
        var servers: [TransferServer]?
        var item: MagicItem
        var serverIdentifier = "phone-a"
        var menuItemTemplateServerId = "phone-a"
        var tabs: [CarPlayTab] = [
            .quickAccess,
            .dashboard(.init(serverId: nil, path: "home")),
            .dashboard(.init(serverId: "phone-a", path: "kitchen")),
        ]
    }

    private func exportFile(
        servers: [TransferServer]?,
        item: MagicItem = MagicItem(
            id: "light.kitchen",
            serverId: "phone-a",
            type: .entity,
            action: .runScript("phone-a", "script.movie"),
            tapAction: .assist("phone-a", "pipeline", true)
        )
    ) throws -> Data {
        try JSONEncoder().encode(File(servers: servers, item: item))
    }

    /// Reads `file` on a device whose servers are `servers`, instance IDs by identifier.
    private func importFile(_ file: Data, on servers: [String: String?]) throws -> File {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        let manager = FakeServerManager(initial: 0)
        for (identifier, instanceID) in servers {
            var info = ServerInfo.fake()
            info.instanceID = instanceID
            manager.add(identifier: .init(rawValue: identifier), serverInfo: info)
        }
        Current.servers = manager
        return try JSONDecoder().decode(File.self, from: TransferServer.localizingIdentifiers(in: file))
    }
}
