import Foundation
import HADashboardPanelsKit

/// What the preview host answers the Zigbee panel with: a small network (a coordinator, two
/// routers, three end devices of which one is offline and one never finished its setup), two
/// groups, the options, and a device that joins when the network is opened. What the pages change
/// (groups, their members, the options, the channel, removed devices) is kept, so the demo shows
/// it; nothing is sent anywhere.
@MainActor
final class DashboardZHAPreviewServer {
    private(set) var devices = DashboardZHAPreviewFixtures.devices
    private(set) var groups = DashboardZHAPreviewFixtures.groups
    private(set) var configuration = DashboardZHAPreviewFixtures.configuration
    private(set) var channel = 15
    /// Where the adapter is, for a page that should draw the multiprotocol app's case.
    var devicePath = "/dev/ttyUSB0"
    /// Whether the backup the coordinator hands out is complete.
    var backupIsComplete = true
    /// What the pairing subscription sends, oldest first; it then stays open, as a network that
    /// is open for joining does. `nil` ends it at once, as a search that is over.
    var permitMessages: [HADashboardValue]? = DashboardZHAPreviewFixtures.permitMessages
    /// What the reconfiguration sends, oldest first.
    var reconfigureMessages = DashboardZHAPreviewFixtures.reconfigureMessages

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: ZHAServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .devices:
            return .success(.array(devices))
        case let .device(ieee):
            guard let device = devices.first(where: { $0["ieee"]?.stringValue == ieee }) else {
                return .failure(DashboardPanelError(message: "ZHA Device not found"))
            }
            return .success(device)
        case let .bindableDevices(ieee):
            return .success(.array(devices.filter {
                $0["ieee"]?.stringValue != ieee && $0["device_type"]?.stringValue != "Coordinator"
            }))
        case .groupableDevices:
            return .success(.array(DashboardZHAPreviewFixtures.endpoints(of: devices)))
        case .clusters:
            return .success(DashboardZHAPreviewFixtures.clusters)
        case .clusterAttributes:
            return .success(DashboardZHAPreviewFixtures.attributes)
        case .clusterCommands:
            return .success(DashboardZHAPreviewFixtures.commands)
        case .readAttribute:
            return .success("1")
        case .groups:
            return .success(.array(groups))
        case let .group(id):
            return group(id).map { .success($0) } ?? .failure(DashboardPanelError(message: "ZHA Group not found"))
        case let .addGroup(name, id, members):
            let groupId = id ?? ((groups.compactMap { $0["group_id"]?.intValue }.max() ?? 0) + 1)
            let group: HADashboardValue = [
                "name": .string(name), "group_id": .number(Double(groupId)),
                "members": .array(endpoints(members ?? [])),
            ]
            groups.append(group)
            return .success(group)
        case let .removeGroups(ids):
            groups.removeAll { ids.contains($0["group_id"]?.intValue ?? -1) }
            return .success(.array(groups))
        case let .addGroupMembers(groupId, members):
            return change(groupId) { $0 + self.endpoints(members) }
        case let .removeGroupMembers(groupId, members):
            return change(groupId) { current in
                current.filter { endpoint in
                    !members.contains { member in
                        endpoint["device"]?["ieee"]?.stringValue == member.ieee
                            && endpoint["endpoint_id"]?.intValue == member.endpointId
                    }
                }
            }
        case .configuration:
            return .success(configuration)
        case let .updateConfiguration(data):
            configuration = configuration.merging(["data": data])
            return .success(.null)
        case .networkSettings:
            return .success(DashboardZHAPreviewFixtures.networkSettings(channel: channel, path: devicePath))
        case .createNetworkBackup:
            return .success([
                "backup": DashboardZHAPreviewFixtures.backup(channel: channel),
                "is_complete": .bool(backupIsComplete),
            ])
        case .networkBackups:
            return .success([DashboardZHAPreviewFixtures.backup(channel: channel)])
        case let .changeChannel(new):
            channel = new ?? 20
            return .success(.null)
        case let .removeDevice(ieee):
            devices.removeAll { $0["ieee"]?.stringValue == ieee }
            return .success(.null)
        case .bindDevices, .unbindDevices, .bindDeviceToGroup, .unbindDeviceFromGroup, .writeAttribute,
             .issueCommand, .restoreNetworkBackup, .refreshTopology:
            return .success(.null)
        }
    }

    /// What the server sends to a subscription.
    func events(_ subscription: ZHAServerSubscription) -> AsyncStream<HADashboardValue> {
        switch subscription {
        case .permitJoin:
            guard let permitMessages else {
                return AsyncStream { $0.finish() }
            }
            // Open until whoever listens stops, as the network is.
            return AsyncStream { continuation in
                for message in permitMessages {
                    continuation.yield(message)
                }
            }
        case .reconfigure:
            let messages = reconfigureMessages
            return AsyncStream { continuation in
                for message in messages {
                    continuation.yield(message)
                }
                continuation.finish()
            }
        }
    }

    private func group(_ id: Int) -> HADashboardValue? {
        groups.first { $0["group_id"]?.intValue == id }
    }

    private func endpoints(_ members: [ZHAGroupMember]) -> [HADashboardValue] {
        DashboardZHAPreviewFixtures.endpoints(of: devices).filter { endpoint in
            members.contains { member in
                endpoint["device"]?["ieee"]?.stringValue == member.ieee
                    && endpoint["endpoint_id"]?.intValue == member.endpointId
            }
        }
    }

    private func change(
        _ groupId: Int,
        _ members: ([HADashboardValue]) -> [HADashboardValue]
    ) -> Result<HADashboardValue, DashboardPanelError> {
        guard let index = groups.firstIndex(where: { $0["group_id"]?.intValue == groupId }) else {
            return .failure(DashboardPanelError(message: "ZHA Group not found"))
        }
        groups[index] = groups[index].merging(["members": .array(members(groups[index]["members"]?.arrayValue ?? []))])
        return .success(groups[index])
    }
}
