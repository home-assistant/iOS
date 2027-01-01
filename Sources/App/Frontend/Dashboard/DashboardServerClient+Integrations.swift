import AppIntents
import Foundation
import HAKit
import Shared

// MARK: - The connectivity list and the integrations' panels

extension DashboardServerClient {
    /// What the integrations' panels follow on the server, and nothing else.
    nonisolated static let integrationsSubscriptions: Set<DashboardServerSubscription> = [
        .zhaPermitJoin, .zhaReconfigure,
        .zwaveAddNode, .zwaveRemoveNode, .zwaveRemoveFailedNode, .zwaveRefreshNodeInfo, .zwaveBackupNVM,
        .zwaveRestoreNVM, .zwaveNewDevices, .zwaveNodeStatus, .zwaveConfigParameterUpdates,
        .zwaveRebuildRoutesProgress, .zwaveControllerStatistics, .zwaveNodeStatistics, .zwaveS2Inclusion,
        .zwaveFirmwareUpdateStatus, .zwaveLogUpdates,
        .matterNetworkTopology, .threadRouters,
        .bluetoothAdvertisements, .bluetoothScannerDetails, .bluetoothConnectionAllocations, .bluetoothScannerState,
        .mqttTopic, .lorawanDevices,
    ]

    /// What a request of the panels is sent as through their hidden App Intent: a command with its
    /// fields, or an action as `call_service` with what the frontend sends beside its type. `nil`
    /// for a request over REST (a Z-Wave firmware uploaded), which no page makes and nothing sends.
    nonisolated static func integrationsCommand(
        of message: IntegrationServerMessage
    ) -> (name: String, fields: HADashboardValue)? {
        switch message {
        case let .command(type, data):
            return (type, data)
        case .action:
            var fields = message.webSocketMessage?.objectValue ?? [:]
            let type = fields.removeValue(forKey: "type")?.stringValue ?? ""
            return (type, .object(fields))
        case .rest:
            return nil
        }
    }

    /// Reads what an integration's panel shows, or asks the server to do what it offers, through the
    /// panels' hidden App Intent. The server's reply, or what it said went wrong.
    ///
    /// Each request's fields are sent as the pages give them, a `null` among them as `null`. A
    /// request that is none of the panels' own is not sent at all. Nothing of what is sent is
    /// logged, and of a command that carries a key, a code or a password not what the server says
    /// of it either: it can quote what it refused.
    func integrations(_ request: IntegrationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        let sent = Self.integrationsCommand(of: request.message)
        guard let sent, let command = DashboardServerCommand(rawValue: sent.name),
              IntegrationsAppIntent.commands.contains(command),
              let dataJSON = sent.fields.jsonText else {
            Current.Log.error("Dashboard: \(sent?.name ?? "REST") is not a request the integrations' panels send")
            return .failure(DashboardPanelError(message: nil))
        }
        do {
            let reply = try await IntegrationsAppIntent(
                serverId: server.identifier.rawValue,
                command: command,
                dataJSON: dataJSON
            ).perform().value
            return await .success(.reading(reply: reply))
        } catch {
            Current.Log.error(Self.integrationsFailureLog(command, error: error))
            return .failure(Self.dashboardsError(error))
        }
    }

    /// What is logged of a panel's command that failed: its name and what went wrong, or for a
    /// command that carries a secret its name and the kind of failure alone.
    nonisolated static func integrationsFailureLog(_ command: DashboardServerCommand, error: Error) -> String {
        IntegrationsAppIntent.unloggedCommands.contains(command)
            ? automationsFailureLog(command.rawValue, error: error)
            : "Dashboard: \(command.rawValue) failed: \(error)"
    }

    /// Follows what a panel follows on the server for as long as the stream is read, and closes the
    /// subscription on the server when it is let go of. A server that refuses the subscription, or
    /// a subscription that is none of the panels', ends the stream at once.
    ///
    /// A subscription that starts something (devices let into a Zigbee network, a Z-Wave device
    /// included or removed, a node interviewed, an adapter's memory read) is asked for once: when
    /// the connection comes back it is not asked for again, since it would be started twice. Its
    /// stream ends when the connection drops.
    func integrationsEvents(_ subscription: IntegrationsServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { continuation in
            guard case let .command(type, data) = subscription.message,
                  let name = DashboardServerSubscription(rawValue: type),
                  Self.integrationsSubscriptions.contains(name),
                  let api = Current.api(for: server),
                  let fields = data.anyValue as? [String: Any] else {
                continuation.finish()
                return
            }
            let connection = DashboardServerConnection(connection: api.connection)
            let failed: @MainActor (HAError) -> Void = { error in
                // What the server says of what it refused can quote it: only the kind of failure is logged.
                Current.Log.info(Self.automationsFailureLog(name.rawValue, error: error))
                continuation.finish()
            }
            let handler: @MainActor (HADashboardValue) -> Void = { message in
                continuation.yield(message)
            }
            let lost: @MainActor () -> Void = {
                Current.Log.info("Dashboard: the connection dropped during \(name.rawValue)")
                continuation.finish()
            }
            let token = Self.isSentOnce(subscription, as: name)
                ? connection.subscribeOnce(to: name, data: fields, failed: failed, lost: lost, handler: handler)
                : connection.subscribe(to: name, data: fields, failed: failed, handler: handler)
            continuation.onTermination = { _ in
                token.cancel()
            }
        }
    }

    /// Whether a subscription is sent once: when the kit says opening it changes something, or the
    /// app's own vocabulary says it starts something.
    nonisolated static func isSentOnce(
        _ subscription: IntegrationsServerSubscription,
        as name: DashboardServerSubscription
    ) -> Bool {
        subscription.changesServer || name.startsOnServer
    }
}
