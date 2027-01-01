import Foundation
import Shared

/// A server referenced by an export file.
///
/// `identifier` is only this install's name for the server: another device can hold the same Home
/// Assistant under a different one. The instance ID is what both have in common.
struct TransferServer: Codable, Equatable {
    let identifier: String
    let instanceID: String?

    static var current: [TransferServer] {
        Current.servers.all.map { .init(identifier: $0.identifier.rawValue, instanceID: $0.info.instanceID) }
    }

    /// Rewrites the server references of an export file to the identifiers this device uses. A server
    /// this device does not have keeps an identifier unknown here, and is dropped by the import.
    static func localizingIdentifiers(in data: Data) throws -> Data {
        guard let exported = try JSONDecoder().decode(ServerList.self, from: data).servers else { return data }
        let identifiers = localIdentifiers(for: exported)
        guard !identifiers.isEmpty else { return data }
        Current.Log.info("Renaming \(identifiers.count) exported server(s) to match this device")
        let json = try JSONSerialization.jsonObject(with: data)
        return try JSONSerialization.data(withJSONObject: replacing(identifiers, in: json, under: nil))
    }

    private struct ServerList: Decodable {
        let servers: [TransferServer]?
    }

    /// The keys an export file keeps server identifiers under.
    private enum ReferenceKey: String {
        case serverId
        case serverIdentifier
        case menuItemTemplateServerId
        /// CarPlay tabs, where a dashboard names its server.
        case tabs
    }

    /// The `ItemAction` cases whose first value is a server identifier.
    private enum ServerAction: String {
        case performAction
        case runScript
        case assist

        static let serverKey = "_0"
    }

    private func isSameInstance(as other: TransferServer) -> Bool {
        instanceID?.isEmpty == false && instanceID == other.instanceID
    }

    private func isAnotherInstance(than other: TransferServer) -> Bool {
        instanceID != nil && other.instanceID != nil && instanceID != other.instanceID
    }

    /// The new identifier of each exported server that needs one.
    private static func localIdentifiers(for exported: [TransferServer]) -> [String: String] {
        let local = current
        return exported.reduce(into: [:]) { result, server in
            let namesake = local.first { $0.identifier == server.identifier }
            if let namesake, !namesake.isAnotherInstance(than: server) { return }

            let matches = local.filter { $0.isSameInstance(as: server) }
            if matches.count == 1, exported.filter({ $0.isSameInstance(as: server) }).count == 1 {
                result[server.identifier] = matches[0].identifier
            } else if exported.count == 1, local.count == 1, !local[0].isAnotherInstance(than: server) {
                // Home Assistant before 2026.10 does not report its instance ID. With a single server
                // on each side there is only one it can be.
                result[server.identifier] = local[0].identifier
            } else if namesake != nil {
                // Another server uses this identifier here, so the import must not find it.
                result[server.identifier] = UUID().uuidString
            }
        }
    }

    private static func replacing(_ identifiers: [String: String], in json: Any, under key: String?) -> Any {
        switch json {
        case let string as String:
            return replacing(identifiers, in: string, under: key.flatMap(ReferenceKey.init))
        case let array as [Any]:
            return array.map { replacing(identifiers, in: $0, under: key) }
        case let dictionary as [String: Any]:
            let isServerAction = key.flatMap(ServerAction.init) != nil
            return dictionary.reduce(into: [String: Any]()) { result, entry in
                let isServer = isServerAction && entry.key == ServerAction.serverKey
                let key = isServer ? ReferenceKey.serverId.rawValue : entry.key
                result[entry.key] = replacing(identifiers, in: entry.value, under: key)
            }
        default:
            return json
        }
    }

    private static func replacing(
        _ identifiers: [String: String],
        in string: String,
        under key: ReferenceKey?
    ) -> String {
        switch key {
        case .serverId, .serverIdentifier, .menuItemTemplateServerId:
            return identifiers[string] ?? string
        case .tabs:
            guard case let .dashboard(dashboard) = CarPlayTab(rawValue: string),
                  let identifier = dashboard.serverId.flatMap({ identifiers[$0] }) else { return string }
            return CarPlayTab.dashboard(.init(serverId: identifier, path: dashboard.path)).rawValue
        case nil:
            return string
        }
    }
}
