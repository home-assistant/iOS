import Foundation
import HAKit
import NetworkExtension
import PromiseKit
import Shared

// Local push through an app push provider extension exists on iOS only, so everything that drives one is
// left out of the Mac app, which keeps the connection open itself (`NotificationManagerLocalPushInterfaceDirect`).
#if os(iOS)
final class NotificationManagerLocalPushInterfaceExtension: NSObject, NotificationManagerLocalPushInterface {
    /// Delay in seconds before reloading managers after configuration changes.
    /// This allows the system to persist changes before attempting to reload them.
    private static let managerReloadDelay: TimeInterval = 0.5
    private static let appOpenRetryDelays: [TimeInterval] = [10, 30, 60]

    private var observers = [Observer]()
    private var syncStates: PerServerContainer<LocalPushStateSync>!
    private var managers = [Identifier<Server>: [NEAppPushManager]]()
    private var appOpenRetryWorkItems = [DispatchWorkItem]()
    typealias ManagerLoader = (@escaping ([NEAppPushManager]?, Error?) -> Void) -> Void

    private let loadManagers: ManagerLoader

    private var isUpdatingManagers = false
    private var queuedManagerUpdate: (reason: LocalPushRetryReason?, targetServer: Server?, currentSSID: String?)?

    private var tokens: [NSKeyValueObservation] = [] {
        didSet {
            for token in oldValue where !tokens.contains(where: { $0 === token }) {
                token.invalidate()
            }
        }
    }

    func status(for server: Server) -> NotificationManagerLocalPushStatus {
        if managers[server.identifier, default: []].contains(where: \.isActive) {
            if let state = syncStates[server].value {
                // manager is running and we have a value synced
                return .allowed(state)
            } else {
                // manager claims to be running but push provider didn't set sync status
                return .disabled
            }
        } else {
            // manager isn't running
            return .disabled
        }
    }

    func addObserver(
        for server: Server,
        handler: @escaping (NotificationManagerLocalPushStatus) -> Void
    ) -> HACancellable {
        let observer = Observer(server: server, handler: handler)
        observers.append(observer)
        return HABlockCancellable { [weak self] in
            self?.observers.removeAll(where: { $0 == observer })
        }
    }

    private struct Observer: Equatable {
        var identifier = UUID()
        var server: Server
        var handler: (NotificationManagerLocalPushStatus) -> Void

        static func == (lhs: Observer, rhs: Observer) -> Bool {
            lhs.identifier == rhs.identifier
        }
    }

    private func notifyObservers(for servers: [Server] = Current.servers.all) {
        for observer in observers where servers.contains(observer.server) {
            let status = status(for: observer.server)
            observer.handler(status)
        }
    }

    init(loadManagers: @escaping ManagerLoader = { completion in
        NEAppPushManager.loadAllFromPreferences(completionHandler: completion)
    }) {
        self.loadManagers = loadManagers
        super.init()
        self.syncStates = PerServerContainer<LocalPushStateSync>(constructor: { [weak self] server in
            let sync = LocalPushStateSync(settingsKey: PushProviderConfiguration.defaultSettingsKey(for: server))
            let token = sync.observe { [weak self] _ in
                self?.notifyObservers(for: [server])
            }
            return .init(sync, destructor: { _, _ in token.cancel() })
        })
        Current.servers.add(observer: self)

        updateManagers()
    }

    func retryLocalPush(for server: Server?, reason: LocalPushRetryReason) {
        Task { [weak self] in
            guard let self else { return }
            let currentSSID = await Current.connectivity.currentWiFiSSID()
            let servers = retryEligibleServers(targetServer: server, currentSSID: currentSSID)
            guard !servers.isEmpty else {
                Current.Log.info("Skipping local push retry for \(reason.eventValue), no eligible servers")
                logRetryDiagnostics(reason: reason, targetServer: server, managers: [], error: nil)
                return
            }

            Current.Log.info("Retrying local push for \(servers.count) server(s), reason: \(reason.eventValue)")
            updateManagers(reason: reason, targetServer: server, currentSSID: currentSSID)
        }
    }

    func scheduleAppOpenLocalPushRetries() {
        cancelAppOpenRetryWorkItems()

        retryLocalPush(for: nil, reason: .appOpen)

        for delay in Self.appOpenRetryDelays {
            let workItem = DispatchWorkItem { [weak self] in
                self?.retryLocalPush(for: nil, reason: .appOpenDelayed(seconds: delay))
            }
            appOpenRetryWorkItems.append(workItem)
            DispatchQueue.main.asyncAfter(deadline: .now() + delay, execute: workItem)
        }
    }

    private func cancelAppOpenRetryWorkItems() {
        appOpenRetryWorkItems.forEach { $0.cancel() }
        appOpenRetryWorkItems.removeAll()
    }

    private func finishManagerUpdate() {
        isUpdatingManagers = false
        guard let queued = queuedManagerUpdate else { return }
        queuedManagerUpdate = nil
        updateManagers(reason: queued.reason, targetServer: queued.targetServer, currentSSID: queued.currentSSID)
    }

    /// A retry on the matching network with a manager iOS never activated: saving it again is
    /// ignored by the system, only a freshly created manager gets a new provider session.
    private func shouldRecreate(
        _ manager: NEAppPushManager,
        ssid: String,
        reason: LocalPushRetryReason?,
        currentSSID: String?
    ) -> Bool {
        reason != nil && currentSSID == ssid && !manager.isActive
    }

    private func handleLoadedManagers(
        _ managers: [NEAppPushManager]?,
        error: Error?,
        reason: LocalPushRetryReason?,
        targetServer: Server?,
        currentSSID: String?
    ) {
        if let error {
            Current.Log.error("failed to load local push managers: \(error)")
            if let reason {
                logRetryDiagnostics(
                    reason: reason,
                    targetServer: targetServer,
                    managers: managers ?? [],
                    error: error
                )
            }
            finishManagerUpdate()
            return
        }

        let encoder = JSONEncoder()

        var updatedManagers = [ConfigureManager]()
        var usedManagers = Set<NEAppPushManager>()
        var staleManagers = [NEAppPushManager]()
        var recreations = [(ssid: String, servers: [Server])]()
        var hasDirtyManagers = false

        // update or create managers for the servers we have
        for (ssid, servers) in serversBySSID() {
            Current.Log.info("configuring push for \(LogRedaction.redact(ssid, as: .ssid)): \(servers)")

            let existing = managers?.first(where: { $0.matchSSIDs == [ssid] })
            if let existing {
                usedManagers.insert(existing)
            }
            if let existing, shouldRecreate(existing, ssid: ssid, reason: reason, currentSSID: currentSSID) {
                Current.Log.info("recreating inactive push manager for \(LogRedaction.redact(ssid, as: .ssid))")
                staleManagers.append(existing)
                recreations.append((ssid: ssid, servers: servers))
                hasDirtyManagers = true
                continue
            }
            let updated = updateManager(
                existingManager: existing,
                ssid: ssid,
                servers: servers,
                encoder: encoder,
                reason: reason
            )
            updatedManagers.append(updated)
            if updated.isDirty {
                hasDirtyManagers = true
            }
        }

        // remove any existing managers that didn't match, plus the stale ones being recreated
        let removals = DispatchGroup()
        let unusedManagers = (managers ?? []).filter { !usedManagers.contains($0) }
        for manager in unusedManagers + staleManagers {
            removals.enter()
            manager.removeFromPreferences { error in
                Current.Log.info("remove unused manager \(manager) result: \(String(describing: error))")
                removals.leave()
            }
        }

        removals.notify(queue: .main) { [weak self] in
            self?.finishLoadedManagers(
                updatedManagers,
                recreating: recreations,
                loaded: managers ?? [],
                hasDirtyManagers: hasDirtyManagers,
                reason: reason,
                targetServer: targetServer
            )
        }
    }

    private func finishLoadedManagers(
        _ updatedManagers: [ConfigureManager],
        recreating recreations: [(ssid: String, servers: [Server])],
        loaded managers: [NEAppPushManager],
        hasDirtyManagers: Bool,
        reason: LocalPushRetryReason?,
        targetServer: Server?
    ) {
        let encoder = JSONEncoder()
        let recreated = recreations.map { recreation in
            updateManager(
                existingManager: nil,
                ssid: recreation.ssid,
                servers: recreation.servers,
                encoder: encoder,
                reason: reason
            )
        }

        configure(managers: updatedManagers + recreated)
        if let reason, !hasDirtyManagers {
            logRetryDiagnostics(reason: reason, targetServer: targetServer, managers: managers, error: nil)
        }

        // If we made changes to managers, reload them after a brief delay to ensure
        // the system picks up the changes, especially when enabling local push
        // while already on the internal network
        if hasDirtyManagers {
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.managerReloadDelay) { [weak self] in
                self?.reloadManagersAfterSave(reason: reason, targetServer: targetServer)
            }
        } else {
            finishManagerUpdate()
        }
    }

    private func updateManagers(
        reason: LocalPushRetryReason? = nil,
        targetServer: Server? = nil,
        currentSSID: String? = nil
    ) {
        guard Thread.isMainThread else {
            DispatchQueue.main.async { [weak self] in
                self?.updateManagers(reason: reason, targetServer: targetServer, currentSSID: currentSSID)
            }
            return
        }
        guard !isUpdatingManagers else {
            Current.Log.info("coalescing local push manager update for \(reason?.eventValue ?? "none")")
            queuedManagerUpdate = (
                reason: reason ?? queuedManagerUpdate?.reason,
                targetServer: targetServer ?? queuedManagerUpdate?.targetServer,
                currentSSID: currentSSID ?? queuedManagerUpdate?.currentSSID
            )
            return
        }
        isUpdatingManagers = true
        Current.Log.info()

        loadManagers { [weak self] managers, error in
            DispatchQueue.main.async {
                self?.handleLoadedManagers(
                    managers,
                    error: error,
                    reason: reason,
                    targetServer: targetServer,
                    currentSSID: currentSSID
                )
            }
        }
    }

    /// Reloads manager configurations from system preferences after they have been saved.
    /// This ensures the NetworkExtension framework picks up configuration changes,
    /// particularly when enabling local push while already on the internal network.
    ///
    /// Note: This only configures managers that were successfully saved by updateManagers().
    /// Managers for removed SSIDs or disabled servers are intentionally not recreated.
    private func reloadManagersAfterSave(
        reason: LocalPushRetryReason? = nil,
        targetServer: Server? = nil
    ) {
        Current.Log.info("Reloading managers after configuration changes")

        loadManagers { [weak self] managers, error in
            DispatchQueue.main.async {
                self?.handleReloadedManagers(managers, error: error, reason: reason, targetServer: targetServer)
            }
        }
    }

    private func handleReloadedManagers(
        _ managers: [NEAppPushManager]?,
        error: Error?,
        reason: LocalPushRetryReason?,
        targetServer: Server?
    ) {
        if let error {
            Current.Log.error("failed to reload local push managers: \(error)")
            if let reason {
                logRetryDiagnostics(
                    reason: reason,
                    targetServer: targetServer,
                    managers: managers ?? [],
                    error: error
                )
            }
            finishManagerUpdate()
            return
        }

        var configureManagers = [ConfigureManager]()

        // Only configure managers for currently enabled servers with configured SSIDs
        for (ssid, servers) in serversBySSID() {
            if let manager = managers?.first(where: { $0.matchSSIDs == [ssid] }) {
                configureManagers.append(
                    ConfigureManager(ssid: ssid, manager: manager, servers: servers, isDirty: false)
                )
            }
        }

        configure(managers: configureManagers)
        if let reason {
            logRetryDiagnostics(reason: reason, targetServer: targetServer, managers: managers ?? [], error: nil)
        }
        finishManagerUpdate()
    }

    struct ConfigureManager {
        var ssid: String
        var manager: NEAppPushManager
        var servers: [Server]

        /// Indicates whether the manager's configuration has been modified and saved to preferences.
        /// A "dirty" manager is one that had changes to its properties (isEnabled, matchSSIDs,
        /// providerConfiguration, etc.) and was saved via `saveToPreferences()`.
        /// This flag is used to trigger a reload of managers after saving, ensuring the
        /// NetworkExtension framework picks up the configuration changes immediately.
        var isDirty: Bool = false
    }

    private func configure(managers configureManagers: [ConfigureManager]) {
        tokens.removeAll()

        managers = configureManagers.reduce(into: [Identifier<Server>: [NEAppPushManager]]()) { result, value in
            // notify on active state changes
            tokens.append(value.manager.observe(\.isActive) { [weak self, servers = value.servers] manager, _ in
                Current.Log.info(
                    "manager \(LogRedaction.redact(value.ssid, as: .ssid)) is active: \(manager.isActive)"
                )
                self?.notifyObservers(for: servers)
            })

            for server in value.servers {
                result[server.identifier, default: []].append(value.manager)
            }

            value.manager.delegate = self
        }

        Current.Log.verbose("computed managers: \(managers)")

        notifyObservers()
    }

    private func updateManager(
        existingManager: NEAppPushManager?,
        ssid: String,
        servers: [Server],
        encoder: JSONEncoder,
        reason: LocalPushRetryReason?
    ) -> ConfigureManager {
        let manager = existingManager ?? NEAppPushManager()
        // just toggling isEnabled doesn't seem to kill off the extension reliably, so we remove when unwanted

        // Track whether any configuration properties are modified.
        // "Dirty" means the manager's configuration differs from what's currently saved
        // and requires a call to saveToPreferences() to persist the changes.
        var isDirty = false

        func updateAndDirty<T: Equatable>(_ keyPath: ReferenceWritableKeyPath<NEAppPushManager, T>, _ value: T) {
            if manager[keyPath: keyPath] != value {
                Current.Log.info(keyPath)
                manager[keyPath: keyPath] = value
                isDirty = true
            }
        }

        updateAndDirty(\.isEnabled, true)
        updateAndDirty(\.localizedDescription, "HomeAssistant for \(ssid)")
        updateAndDirty(\.providerBundleIdentifier, AppConstants.BundleID + ".PushProvider")
        updateAndDirty(\.matchSSIDs, [ssid])

        let configurations: [PushProviderConfiguration] = servers.map {
            .init(serverIdentifier: $0.identifier, settingsKey: PushProviderConfiguration.defaultSettingsKey(for: $0))
        }

        do {
            let existing = PushProviderConfiguration.decode(
                from: manager.providerConfiguration[PushProviderConfiguration.providerConfigurationKey] as? Data
            )

            if existing != configurations {
                Current.Log.info(
                    "provider configuration changed from \(String(describing: existing)) to \(configurations)"
                )
                let encoded = try encoder.encode(configurations)
                isDirty = true
                manager.providerConfiguration = [
                    PushProviderConfiguration.providerConfigurationKey: encoded,
                ]
            }
        } catch {
            Current.Log.error("failed to create config for push: \(error)")
            manager.providerConfiguration = [:]
        }

        if isDirty {
            manager.saveToPreferences { [weak self] error in
                Current.Log.info("manager \(manager) saved, error: \(String(describing: error))")
                if let reason, let error {
                    for server in servers {
                        self?.logRetryDiagnostics(
                            reason: reason,
                            targetServer: server,
                            managers: [manager],
                            error: error
                        )
                    }
                }
            }
        }

        return ConfigureManager(ssid: ssid, manager: manager, servers: servers, isDirty: isDirty)
    }

    private func serversBySSID() -> [String: [Server]] {
        // A suspended app has handed its setup to another app: no manager may keep delivering here.
        guard !HomeAssistantAPI.connectionsSuspended else { return [:] }
        return Current.servers.all.reduce(into: [String: [Server]]()) { result, server in
            let connection = server.info.connection

            guard connection.isLocalPushEnabled, connection.address(for: .internal) != nil else {
                return
            }

            for ssid in server.info.connection.internalSSIDs ?? [] {
                result[ssid, default: []].append(server)
            }
        }
    }

    private func retryEligibleServers(targetServer: Server?, currentSSID: String?) -> [Server] {
        (targetServer.map { [$0] } ?? Current.servers.all).filter { server in
            LocalPushRetryDiagnostics.canRetry(server: server, currentSSID: currentSSID)
        }
    }

    private func logRetryDiagnostics(
        reason: LocalPushRetryReason,
        targetServer: Server?,
        managers loadedManagers: [NEAppPushManager],
        error: Error?
    ) {
        Task { [weak self] in
            guard let self else { return }
            await performLogRetryDiagnostics(
                reason: reason,
                targetServer: targetServer,
                managers: loadedManagers,
                error: error
            )
        }
    }

    private func performLogRetryDiagnostics(
        reason: LocalPushRetryReason,
        targetServer: Server?,
        managers loadedManagers: [NEAppPushManager],
        error: Error?
    ) async {
        let currentSSID = await Current.connectivity.currentWiFiSSID()
        let servers = (targetServer.map { [$0] } ?? Current.servers.all).filter { server in
            LocalPushRetryDiagnostics.matchesExpectedNetworkConditions(server: server, currentSSID: currentSSID)
        }

        for server in servers {
            let serverManagers = managers[server.identifier, default: []]
            let loadedServerManagers = loadedManagers.filter { manager in
                (server.info.connection.internalSSIDs ?? []).contains { manager.matchSSIDs.contains($0) }
            }
            let managerCount = max(serverManagers.count, loadedServerManagers.count)
            let activeManagerCount = max(
                serverManagers.filter(\.isActive).count,
                loadedServerManagers.filter(\.isActive).count
            )

            let isDisabledStatus: Bool
            if case .disabled = status(for: server) {
                isDisabledStatus = true
            } else {
                isDisabledStatus = false
            }

            guard error != nil || activeManagerCount == 0 || isDisabledStatus else {
                continue
            }

            let payload = LocalPushRetryDiagnostics.payload(
                server: server,
                reason: reason,
                currentSSID: currentSSID,
                managerCount: managerCount,
                activeManagerCount: activeManagerCount,
                error: error
            )
            Current.clientEventStore.addEvent(ClientEvent(
                text: "Local Push retry did not enable",
                type: .settings,
                payload: payload
            ))
        }
    }
}
#endif

enum LocalPushRetryDiagnostics {
    static func matchesExpectedNetworkConditions(server: Server, currentSSID: String?) -> Bool {
        guard server.info.connection.isLocalPushEnabled,
              let currentSSID,
              server.info.connection.internalSSIDs?.contains(currentSSID) == true else {
            return false
        }

        return true
    }

    static func canRetry(server: Server, currentSSID: String?) -> Bool {
        matchesExpectedNetworkConditions(server: server, currentSSID: currentSSID) &&
            server.info.connection.address(for: .internal) != nil
    }

    static func payload(
        server: Server,
        reason: LocalPushRetryReason,
        currentSSID: String?,
        managerCount: Int,
        activeManagerCount: Int,
        error: Error?
    ) -> [String: Any] {
        [
            "server_id": server.identifier.rawValue,
            "server_name": server.info.name,
            "reason": reason.eventValue,
            "current_ssid": currentSSID ?? "",
            "configured_ssids": server.info.connection.internalSSIDs ?? [],
            "local_push_enabled": server.info.connection.isLocalPushEnabled,
            "has_internal_url": server.info.connection.address(for: .internal) != nil,
            "manager_count": managerCount,
            "active_manager_count": activeManagerCount,
            "error": error.map { String(describing: $0) } ?? "",
        ]
    }
}

#if os(iOS)
extension NotificationManagerLocalPushInterfaceExtension: ServerObserver {
    func serversDidChange(_ serverManager: ServerManager) {
        updateManagers(reason: .serverChanged)
    }
}

extension NotificationManagerLocalPushInterfaceExtension: NEAppPushDelegate {
    func appPushManager(
        _ manager: NEAppPushManager,
        didReceiveIncomingCallWithUserInfo userInfo: [AnyHashable: Any] = [:]
    ) {
        // we do not have calls
    }
}
#endif
