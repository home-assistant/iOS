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

    /// Rewrites the server identifiers of an export file to the ones this device uses, wherever they
    /// appear. A server this device does not have keeps its identifier, and is dropped by the import.
    static func localizingIdentifiers(in data: Data) throws -> Data {
        guard let exported = try JSONDecoder().decode(ServerList.self, from: data).servers else { return data }
        let identifiers = localIdentifiers(for: exported)
        guard !identifiers.isEmpty else { return data }
        Current.Log.info("Matched \(identifiers.count) exported server(s) to the ones on this device")
        let json = try JSONSerialization.jsonObject(with: data)
        return try JSONSerialization.data(withJSONObject: replacing(identifiers, in: json))
    }

    private struct ServerList: Decodable {
        let servers: [TransferServer]?
    }

    /// The local identifier of each exported server this device knows under another one.
    private static func localIdentifiers(for exported: [TransferServer]) -> [String: String] {
        let local = current
        return exported.reduce(into: [:]) { result, server in
            guard !local.contains(where: { $0.identifier == server.identifier }) else { return }
            if let match = local.first(where: { $0.instanceID != nil && $0.instanceID == server.instanceID }) {
                result[server.identifier] = match.identifier
            } else if exported.count == 1, local.count == 1, server.instanceID == nil || local[0].instanceID == nil {
                // Home Assistant before 2026.10 does not report its instance ID. With a single server
                // on each side there is only one it can be.
                result[server.identifier] = local[0].identifier
            }
        }
    }

    private static func replacing(_ identifiers: [String: String], in json: Any) -> Any {
        switch json {
        case let string as String:
            return identifiers[string] ?? string
        case let array as [Any]:
            return array.map { replacing(identifiers, in: $0) }
        case let dictionary as [String: Any]:
            return dictionary.mapValues { replacing(identifiers, in: $0) }
        default:
            return json
        }
    }
}
