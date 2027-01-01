import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Shared state: swaps `Current.servers`.
@Suite(.sharedState)
struct TransferServerTests {
    private let item = MagicItem(
        id: "light.kitchen",
        serverId: "phone-a",
        type: .entity,
        action: .runScript("phone-a", "script.movie"),
        tapAction: .assist("phone-a", "pipeline", true)
    )

    /// The same Home Assistant is matched by its instance ID, whatever each device calls it, in the
    /// item as well as in its actions.
    @Test func identifiersFollowTheInstanceID() throws {
        let file = try exportFile(servers: [
            .init(identifier: "phone-a", instanceID: "home"),
            .init(identifier: "phone-a-cabin", instanceID: "cabin"),
        ])

        let imported = try importedItem(from: file, on: ["phone-b-office": "office", "phone-b": "home"])

        #expect(imported.serverId == "phone-b")
        #expect(imported.action == .runScript("phone-b", "script.movie"))
        #expect(imported.tapAction == .assist("phone-b", "pipeline", true))
    }

    /// Home Assistant before 2026.10 reports no instance ID; a single server on both sides is the same.
    @Test func theOnlyServerMatchesWithoutAnInstanceID() throws {
        let file = try exportFile(servers: [.init(identifier: "phone-a", instanceID: nil)])

        let withoutInstanceID = try importedItem(from: file, on: ["phone-b": nil])
        let withInstanceID = try importedItem(from: file, on: ["phone-b": "home"])
        #expect(withoutInstanceID.serverId == "phone-b")
        #expect(withInstanceID.serverId == "phone-b")
    }

    @Test(arguments: [
        ["phone-b": "another-home"],
        ["phone-b": nil, "phone-b-cabin": nil],
        ["phone-a": "home", "phone-b": "home"],
        [:],
    ] as [[String: String?]])
    func identifiersStayWithoutAMatch(servers: [String: String?]) throws {
        let file = try exportFile(servers: [.init(identifier: "phone-a", instanceID: "home")])

        let imported = try importedItem(from: file, on: servers)
        #expect(imported.serverId == "phone-a")
    }

    /// Files exported before servers were listed are left as they are.
    @Test func aFileWithoutServersIsUntouched() throws {
        let file = try exportFile(servers: nil)

        let imported = try importedItem(from: file, on: ["phone-b": nil])
        #expect(imported.serverId == "phone-a")
    }

    private struct File: Codable {
        var servers: [TransferServer]?
        var item: MagicItem
    }

    private func exportFile(servers: [TransferServer]?) throws -> Data {
        try JSONEncoder().encode(File(servers: servers, item: item))
    }

    /// Reads `file` on a device whose servers are `servers`, instance IDs by identifier.
    private func importedItem(from file: Data, on servers: [String: String?]) throws -> MagicItem {
        let previousServers = Current.servers
        defer { Current.servers = previousServers }
        let manager = FakeServerManager(initial: 0)
        for (identifier, instanceID) in servers {
            var info = ServerInfo.fake()
            info.instanceID = instanceID
            manager.add(identifier: .init(rawValue: identifier), serverInfo: info)
        }
        Current.servers = manager
        return try JSONDecoder().decode(File.self, from: TransferServer.localizingIdentifiers(in: file)).item
    }
}
