import CoreLocation
import Foundation
import HAKit
import PromiseKit

public struct SensorObserverUpdate {
    public let sensors: Guarantee<[WebhookSensor]>
    public let on: Date

    init(sensors: Guarantee<[WebhookSensor]>) {
        self.sensors = sensors
        self.on = Current.date()
    }
}

public enum SensorContainerUpdateReason {
    /// - Parameters:
    ///   - changedUniqueIDs: the sensors whose enablement changed, which need re-registering so
    ///     Home Assistant enables or disables the matching entities. Empty when the change didn't
    ///     come from a specific set of sensors.
    ///   - serverIDs: the servers the change applies to, so only their registrations are rewritten.
    ///     Empty means every server, for a change that isn't about one in particular.
    case settingsChange(changedUniqueIDs: [String], serverIDs: [Identifier<Server>])
    case signal
}

public protocol SensorObserver: AnyObject {
    func sensorContainer(
        _ container: SensorContainer,
        didUpdate update: SensorObserverUpdate
    )
    func sensorContainer(
        _ container: SensorContainer,
        didSignalForUpdateBecause reason: SensorContainerUpdateReason,
        lastUpdate: SensorObserverUpdate?
    )
}

public struct SensorResponse {
    /// The sensors that require update
    public let sensors: [WebhookSensor]

    fileprivate init(sensors: [WebhookSensor]) {
        self.sensors = sensors
    }
}

public class SensorContainer {
    private let providers = HAProtected<[SensorProvider.Type]>(value: [])
    private let labsProviders = HAProtected<Set<ObjectIdentifier>>(value: [])
    private let observers = HAProtected<NSHashTable<AnyObject>>(value: .init(options: .weakMemory))
    private let providerDependencies: SensorProviderDependencies
    private let enablement = SensorEnablementStore()

    init() {
        self.providerDependencies = SensorProviderDependencies()
        providerDependencies.updateSignalHandler = { [weak self] type in
            self?.updateSignaled(from: type)
        }
    }

    public func register(provider: SensorProvider.Type) {
        providers.mutate { $0.append(provider) }
    }

    /// Registers a provider whose sensors are all in Labs, see `SensorLabs`. A build without the Labs
    /// sensors doesn't run it at all.
    public func register(labsProvider provider: SensorProvider.Type) {
        labsProviders.mutate { $0.insert(ObjectIdentifier(provider)) }
        register(provider: provider)
    }

    public func register(observer: SensorObserver) {
        observers.mutate { $0.add(observer) }

        if let lastUpdate = lastUpdate.read({ $0 }) {
            observer.sensorContainer(self, didUpdate: lastUpdate)
        }
    }

    public func unregister(observer: SensorObserver) {
        observers.mutate { $0.remove(observer) }
    }

    public func isEnabled(sensor: WebhookSensor, for server: Server) -> Bool {
        guard let id = sensor.UniqueID else { return false }
        return isEnabled(uniqueID: id, for: server)
    }

    public func isEnabled(uniqueID: String, for server: Server) -> Bool {
        enablement.isEnabled(uniqueID: uniqueID, forServer: server.identifier)
    }

    public func enabledUniqueIDs(for server: Server) -> Set<String> {
        enablement.enabledUniqueIDs(forServer: server.identifier)
    }

    /// Whether any server is set to receive the sensor, which is what device-level work asks:
    /// observing the camera, reading Apple Health or keeping a signaler running happens once for
    /// the device, however many servers the values go to.
    public func isEnabledForAnyServer(sensor: WebhookSensor) -> Bool {
        guard let id = sensor.UniqueID else { return false }
        return isEnabledForAnyServer(uniqueID: id)
    }

    public func isEnabledForAnyServer(uniqueID: String) -> Bool {
        enablement.isEnabledForAnyServer(uniqueID: uniqueID)
    }

    public func isAllowedToSend(sensor: WebhookSensor, for server: Server) -> Bool {
        guard isEnabled(sensor: sensor, for: server) else { return false }

        switch server.info.setting(for: .sensorPrivacy) {
        case .all: return true
        case .none: return false
        }
    }

    public func setEnabled(_ value: Bool, for sensor: WebhookSensor, on server: Server) {
        guard let id = sensor.UniqueID else { return }
        setEnabled(value, forUniqueID: id, on: server)
    }

    public func setEnabled(_ value: Bool, forUniqueID id: String, on server: Server) {
        setEnabled(value, forUniqueIDs: [id], on: server)
    }

    /// Bulk variant of `setEnabled(_:forUniqueID:on:)`, so changing many sensors at once signals
    /// observers a single time instead of once per sensor.
    public func setEnabled(_ value: Bool, forUniqueIDs ids: [String], on server: Server) {
        setEnabled(value, forUniqueIDs: ids, on: [server])
    }

    /// Applies one choice to every server, for the device-level switches that aren't about a
    /// particular one — kiosk mode turning its own sensors on, say.
    public func setEnabledForAllServers(_ value: Bool, forUniqueIDs ids: [String]) {
        setEnabled(value, forUniqueIDs: ids, on: Current.servers.all)
    }

    public func setEnabledForAllServers(_ value: Bool, forUniqueID id: String) {
        setEnabledForAllServers(value, forUniqueIDs: [id])
    }

    private func setEnabled(_ value: Bool, forUniqueIDs ids: [String], on servers: [Server]) {
        var changedIDs = Set<String>()
        var changedServerIDs = [Identifier<Server>]()

        for server in servers {
            // `filter` rather than a short-circuiting reduce, so every ID is actually written.
            let changed = ids.filter { enablement.setEnabled(value, forUniqueID: $0, forServer: server.identifier) }
            guard !changed.isEmpty else { continue }
            changedIDs.formUnion(changed)
            changedServerIDs.append(server.identifier)
        }

        guard !changedIDs.isEmpty else { return }
        notifySignal(reason: .settingsChange(changedUniqueIDs: Array(changedIDs), serverIDs: changedServerIDs))
    }

    /// Drops a removed server's selection, so the app stops carrying choices for a server the user
    /// no longer has. Adding that server again registers it under a new identifier, so it starts
    /// opt-in like any other new server rather than picking the old choices back up.
    public func forgetSensorSelection(forServerWithIdentifier identifier: Identifier<Server>) {
        let forgotten = enablement.forgetServers(withIdentifiers: [identifier])
        guard !forgotten.isEmpty else { return }
        // Device-level work asks whether any server still wants a sensor, and removing the last one
        // that did changes that answer. Without telling the observers, a camera or Health signaler
        // the gone server was the only reason for keeps running.
        notifySignal(reason: .settingsChange(changedUniqueIDs: Array(forgotten), serverIDs: []))
    }

    /// Starts a first-time install with nothing enabled. Every sensor is opt-in, so an install that
    /// has just been set up reports only what the user switches on.
    public func resetSensorsForFirstRun() {
        guard enablement.resetForFirstRun() else { return }
        notifySignal(reason: .settingsChange(changedUniqueIDs: [], serverIDs: []))
    }

    private let lastUpdate = HAProtected<SensorObserverUpdate?>(value: nil)

    private func currentObservers() -> [SensorObserver] {
        observers.read { $0.allObjects.compactMap { $0 as? SensorObserver } }
    }

    private func setLastUpdate(_ update: SensorObserverUpdate) {
        lastUpdate.mutate { $0 = update }
        for observer in currentObservers() {
            observer.sensorContainer(self, didUpdate: update)
        }
    }

    /// One provider's sensors together with their place in the order values were read in.
    ///
    /// A run only finishes once its *slowest* provider has, which can be seconds after a fast
    /// provider read its value — long enough for a second run to start, read a newer value and
    /// send it first. Carrying the read order is what lets the older values be recognised as such
    /// when the slow run finally gets to send.
    private struct SensorBatch {
        let sensors: [WebhookSensor]
        let readOrder: UInt64
    }

    /// A single sensor value, and where the read that produced it sits in `readOrdering`.
    private struct ReadSensor {
        var sensor: WebhookSensor
        var readOrder: UInt64
    }

    private struct LastSentSensors {
        private var value = [String: ReadSensor]()

        var sensors: AnyCollection<WebhookSensor> {
            AnyCollection(value.values.map(\.sensor))
        }

        mutating func combine(with batches: [SensorBatch], ignoringExisting: Bool) {
            for batch in batches {
                for sensor in batch.sensors {
                    guard let uniqueID = sensor.UniqueID else { continue }

                    if let existing = value[uniqueID] {
                        guard !ignoringExisting else { continue }
                        // Runs overlap and don't finish in the order they started, so a value read
                        // earlier can arrive later. Showing it would blank what the user can see
                        // in sensor settings just as it does the entity in Home Assistant.
                        guard batch.readOrder > existing.readOrder else { continue }
                    }

                    value[uniqueID] = ReadSensor(sensor: sensor, readOrder: batch.readOrder)
                }
            }
        }
    }

    private var lastSentSensors: HAProtected<LastSentSensors> = .init(value: .init())

    /// Numbers each value as it is read, so two of them can be put in order.
    ///
    /// A clock can't do this job: overlapping runs are milliseconds apart, and `Date` moves
    /// backwards whenever the system clock is corrected, which would make a stale value look new.
    private let readOrdering = HAProtected<UInt64>(value: 0)

    /// The newest value handed out for sending to each server, per sensor.
    ///
    /// Home Assistant takes whatever arrives last as the current state, so a run that read a value
    /// before another run did must not be allowed to send it afterwards — that's how a Focus switch
    /// ends up logged as `Work → (blank) → Work`. Kept per server because a value that reached one
    /// server hasn't necessarily reached the others.
    ///
    /// Only state updates take part: registration describes which sensors exist rather than what
    /// they read, so it neither consults nor adds to this.
    private let lastDispatchedReads = HAProtected<[Identifier<Server>: [String: ReadSensor]]>(value: [:])

    func sensors(
        reason: SensorProviderRequest.Reason,
        limitedTo: [SensorProvider.Type]? = nil,
        location: CLLocation? = nil,
        server: Server
    ) -> Guarantee<SensorResponse> {
        let request = SensorProviderRequest(
            reason: reason,
            dependencies: providerDependencies,
            location: location,
            serverVersion: server.info.version
        )

        let generatedBatches = firstly {
            let labsProviders = labsProviders.read { $0 }
            let promises = providers.read { $0 }
                .filter { providerType in
                    SensorLabs.isAvailable || !labsProviders.contains(ObjectIdentifier(providerType))
                }
                .filter { providerType in
                    if let limitedTo {
                        return limitedTo.contains(where: { ObjectIdentifier($0) == ObjectIdentifier(providerType) })
                    } else {
                        return true
                    }
                }
                .map { providerType in providerType.init(request: request) }
                .map { [readOrdering] provider in
                    provider.sensors().map { sensors in
                        // A build without the Labs sensors neither lists nor sends them.
                        let sensors = sensors.filter { SensorLabs.isOffered(uniqueID: $0.UniqueID) }
                        // Numbered as this provider resolves rather than when the run started: a
                        // provider that reads late in a slow run really did read the newer value,
                        // and one that read early in it really didn't.
                        let readOrder = readOrdering.mutate { (next: inout UInt64) -> UInt64 in
                            next += 1
                            return next
                        }
                        return (SensorBatch(sensors: sensors, readOrder: readOrder), provider)
                    }
                }

            return when(resolved: promises)
        }.map { (batches: [Result<(SensorBatch, SensorProvider)>]) -> [SensorBatch] in
            // now that we are done, we don't need to keep a strong reference to the provider instance anymore
            batches.compactMap { (result: Result<(SensorBatch, SensorProvider)>) -> SensorBatch? in
                if case let .fulfilled(value) = result {
                    return value.0
                } else {
                    return nil
                }
            }
        }.map { [weak self] batches -> [SensorBatch] in
            // A limited run only asks some of the providers, so it can't stand in for the complete
            // set the migration needs to decide the sensors whose IDs only exist at runtime.
            if limitedTo == nil {
                let uniqueIDs = batches.flatMap(\.sensors).compactMap(\.UniqueID)
                self?.enablement.seedDynamicIDsIfNeeded(from: Set(uniqueIDs))
            }
            return batches
        }

        setLastUpdate(.init(sensors: generatedBatches.map { [lastSentSensors] new in
            // doesn't store the sent values, that happens when the network request ends
            // this is just what's presented to the user, so we always have the latest version
            let ignoringExisting: Bool
            switch request.reason {
            case .registration:
                // we may want to show sensor settings, so allow even registration-focused data to populate
                // however, we don't allow any registration values to override existing ones
                ignoringExisting = true
            case .trigger:
                ignoringExisting = false
            }

            // Alphabetical, and only alphabetical: switching a sensor on must not move its row out
            // from under whoever just tapped it.
            return lastSentSensors.mutate { lastSentSensors -> AnyCollection<WebhookSensor> in
                lastSentSensors.combine(with: new, ignoringExisting: ignoringExisting)
                return lastSentSensors.sensors
            }.sorted()
        }))

        return generatedBatches.map { [weak self] batches -> SensorResponse in
            guard let self else { return SensorResponse(sensors: batches.flatMap(\.sensors)) }

            return SensorResponse(
                sensors: freshest(of: batches, for: server, reason: request.reason)
                    .map { sensor -> WebhookSensor in
                        let outgoing = self.isAllowedToSend(sensor: sensor, for: server)
                            ? sensor
                            : WebhookSensor(redacting: sensor)

                        if request.reason == .registration {
                            // Registering is the only chance to tell Home Assistant to disable the entity, rather
                            // than leave it enabled and reporting `unavailable` forever.
                            outgoing.Disabled = !self.isEnabled(sensor: sensor, for: server)
                        }

                        return outgoing
                    }
            )
        }
    }

    /// Replaces any value this run read before one already sent to this server, and records the
    /// values that do go out.
    ///
    /// Overlapping runs finish in whatever order their slowest provider allows, so "sent last" and
    /// "read last" are not the same thing — and Home Assistant only knows the former. Without this,
    /// a slow full sensor run started just before a Focus changed overwrites the fresh name a
    /// faster run reported in between, and the entity's history shows a state it was never in.
    ///
    /// The stale value is swapped for the newer one rather than dropped: this run's request
    /// replaces any still in flight for the same server, so leaving the sensor out could cancel
    /// the newer value's own delivery and lose it altogether.
    private func freshest(
        of batches: [SensorBatch],
        for server: Server,
        reason: SensorProviderRequest.Reason
    ) -> [WebhookSensor] {
        guard case .trigger = reason else {
            // Registration describes which sensors exist rather than what they read, and is the
            // only chance to create their entities — nothing here to be out of date.
            return batches.flatMap(\.sensors)
        }

        return lastDispatchedReads.mutate { allServers -> [WebhookSensor] in
            var dispatched = allServers[server.identifier] ?? [:]
            var outgoing = [WebhookSensor]()

            var replaced = [String]()

            for batch in batches {
                for sensor in batch.sensors {
                    guard let uniqueID = sensor.UniqueID else {
                        // Nothing to key freshness on, and the mapper drops it anyway.
                        outgoing.append(sensor)
                        continue
                    }

                    if let newer = dispatched[uniqueID], newer.readOrder > batch.readOrder {
                        replaced.append(uniqueID)
                        outgoing.append(newer.sensor)
                        continue
                    }

                    dispatched[uniqueID] = ReadSensor(sensor: sensor, readOrder: batch.readOrder)
                    outgoing.append(sensor)
                }
            }

            if !replaced.isEmpty {
                // One line for the whole run: an overlap can cover every sensor, on every server.
                Current.Log.verbose(
                    "keeping the values already sent to \(server.info.name) for \(replaced), " +
                        "which this run read before them"
                )
            }

            allServers[server.identifier] = dispatched
            return outgoing
        }
    }

    private func notifySignal(reason: SensorContainerUpdateReason) {
        let update = lastUpdate.read { $0 }
        for observer in currentObservers() {
            observer.sensorContainer(self, didSignalForUpdateBecause: reason, lastUpdate: update)
        }
    }

    /// Live signals arrive in clumps: a Mac app switch fires the frontmost-app signaler twice within
    /// a millisecond, and a CoreAudio device starting fires its listeners several times within a
    /// second. Each signal that reaches the observers is a full provider read and a webhook per
    /// server, so the first signal opens a fixed window and everything inside it becomes one
    /// notification. A sensor reports up to this much later than it did.
    static let signalCoalescingInterval: TimeInterval = 1

    /// Runs the block on the main queue after the delay, holding a background task meanwhile so a
    /// signal from a short background wake on iOS still goes out before the app suspends. Main,
    /// because that is where the signalers used to call observers from. Replaceable in tests, which
    /// shouldn't spend a second per case.
    var scheduleCoalescedSignal: (TimeInterval, @escaping () -> Void) -> Void = { delay, block in
        Current.backgroundTask(withName: BackgroundTask.coalescedSensorSignal.rawValue) { _ -> Promise<Void> in
            Promise { seal in
                DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
                    block()
                    seal.fulfill(())
                }
            }
        }.cauterize()
    }

    /// The signals of the open window, if one is open: how many, and the provider that opened it.
    private struct PendingSignals {
        var count = 0
        var first: SensorProvider.Type?
    }

    /// Signals arrive on whatever thread the system delivers them on.
    private let pendingSignals = HAProtected<PendingSignals>(value: PendingSignals())

    private func updateSignaled(from type: SensorProvider.Type) {
        let opensWindow: Bool = pendingSignals.mutate { pending in
            pending.count += 1
            guard pending.first == nil else { return false }
            pending.first = type
            return true
        }
        guard opensWindow else { return }

        // `Current.sensors` lives as long as the process; weak for the tests, which build one per case.
        scheduleCoalescedSignal(Self.signalCoalescingInterval) { [weak self] in
            self?.flushCoalescedSignal()
        }
    }

    /// Closes the window: its signals become one notification, and the next signal opens a new one.
    private func flushCoalescedSignal() {
        // Reset first, so a signal arriving while observers run opens its own window instead of
        // being swallowed.
        let pending = pendingSignals.mutate { pending -> PendingSignals in
            defer { pending = PendingSignals() }
            return pending
        }
        let first = pending.first.map { String(describing: $0) } ?? "unknown"
        Current.Log.info("live update triggering from \(first), \(pending.count) signal(s) in the window")
        notifySignal(reason: .signal)
    }
}
