import HADashboardUIKit
import SwiftUI

/// The devices a flow added, which its last page has the user name and say the area of, as the
/// frontend's `step-flow-create-entry` does.
@MainActor
final class DataEntryFlowDevicesModel: ObservableObject {
    /// The fields of a device the page shows.
    enum Field: String, CaseIterable {
        case name = "name_by_user"
        case area = "area_id"
    }

    @Published private(set) var devices: [ConfigDevice] = []
    /// Whether the server said which devices there are, for a flow that can have added some.
    @Published private(set) var isRead: Bool
    @Published private(set) var isSaving = false
    /// What the user changed, by device and field: what was not is the server's, which can change it meanwhile.
    @Published private var edits: [String: [String: HADashboardValue]] = [:]

    private let entryId: String?
    private let config: (ConfigServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    private let registries: (RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError>
    private let changes: () -> AsyncStream<HADashboardValue>

    /// - Parameters:
    ///   - entryId: The integration's entry the flow made, `nil` for a flow that made none.
    ///   - changes: The server's events about its devices.
    init(
        entryId: String?,
        config: @escaping (ConfigServerRequest) async -> Result<HADashboardValue, DashboardPanelError>,
        registries: @escaping (RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError>,
        changes: @escaping () -> AsyncStream<HADashboardValue>
    ) {
        self.entryId = entryId
        self.config = config
        self.registries = registries
        self.changes = changes
        self.isRead = entryId == nil
    }

    /// The devices on a host's server; none on one that changes no registries.
    convenience init(host: some DashboardPanelsHost, entryId: String?) {
        let registries = host as? any DashboardRegistriesHost
        self.init(
            entryId: registries == nil ? nil : entryId,
            config: { await host.config($0) },
            registries: { await registries?.registries($0) ?? .failure(DashboardPanelError(message: nil)) },
            changes: { host.events(ofType: "device_registry_updated") }
        )
    }

    /// Reads the devices, and again each time the server's change: an integration goes on adding them
    /// once its flow is over.
    func follow() async {
        guard entryId != nil else {
            return
        }
        // From before they are read, so that no change is missed.
        let events = changes()
        await read()
        for await _ in events {
            await read()
        }
    }

    private func read() async {
        defer { isRead = true }
        guard let entryId, case let .success(answer) = await config(.devices) else {
            return
        }
        devices = ConfigDevice.list(from: answer).filter { $0.configEntries.contains(entryId) }
    }

    // MARK: The fields

    func fields(for device: ConfigDevice) -> [HADashboardFormField] {
        RegistriesDeviceEditor.fields(for: device).filter { Field(rawValue: $0.name) != nil }
    }

    func data(of device: ConfigDevice) -> [String: HADashboardValue] {
        Self.data(of: device).merging(edits[device.id] ?? [:]) { _, edited in edited }.filter { !$0.value.isNull }
    }

    func setData(_ data: [String: HADashboardValue], of device: ConfigDevice) {
        let shown = self.data(of: device)
        for field in Field.allCases.map(\.rawValue) where data[field] != shown[field] {
            edits[device.id, default: [:]][field] = data[field] ?? .null
        }
    }

    /// Whether there is anything to save.
    var hasChanges: Bool {
        devices.contains { !edited($0).isEmpty }
    }

    private static func data(of device: ConfigDevice) -> [String: HADashboardValue] {
        var data: [String: HADashboardValue] = [:]
        data[Field.name.rawValue] = device.displayName.map(HADashboardValue.string)
        data[Field.area.rawValue] = device.areaId.map(HADashboardValue.string)
        return data
    }

    /// What the user changed of a device, as the server is sent it: `null` for what was emptied.
    private func edited(_ device: ConfigDevice) -> [String: HADashboardValue] {
        let before = Self.data(of: device)
        return (edits[device.id] ?? [:])
            .mapValues { RegistriesFormValues.textOrNull($0) }
            .filter { $0.value != RegistriesFormValues.textOrNull(before[$0.key]) }
    }

    // MARK: Saving

    /// Sends what the user changed, then gives the devices' entities the ids that go with it, which have
    /// the device's name and can have its area in them. What went wrong, if anything did: the rest is
    /// done all the same.
    func save(_ words: DashboardFlowStrings) async -> String? {
        let changed = devices.map { (device: $0, changes: edited($0)) }.filter { !$0.changes.isEmpty }
        guard !changed.isEmpty, !isSaving else {
            return nil
        }
        isSaving = true
        defer { isSaving = false }
        var failures: [String] = []
        for (device, changes) in changed {
            if let failure = await failure(of: .updateDevice(deviceId: device.id, changes: changes)) {
                failures.append(String(format: words.deviceNotSaved, failure))
            }
        }
        failures += await renameEntities(of: Set(changed.map(\.device.id)))
            .map { String(format: words.entityNotSaved, $0) }
        return failures.isEmpty ? nil : failures.joined(separator: "\n")
    }

    /// What went wrong, for each request the server refused.
    private func renameEntities(of deviceIds: Set<String>) async -> [String] {
        let entities: [ConfigEntity]
        switch await config(.entities) {
        case let .success(answer): entities = ConfigEntity.list(from: answer)
        case let .failure(error): return [error.message ?? ""]
        }
        let entityIds = entities.filter { $0.deviceId.map(deviceIds.contains) ?? false }.map(\.entityId)
        guard !entityIds.isEmpty else {
            return []
        }
        let ids: HADashboardValue
        switch await registries(.automaticEntityIds(entityIds: entityIds)) {
        case let .success(answer): ids = answer
        case let .failure(error): return [error.message ?? ""]
        }
        var failures: [String] = []
        for entityId in entityIds {
            guard let new = ids[entityId]?.stringValue, new != entityId else {
                continue
            }
            if let failure = await failure(
                of: .updateEntity(entityId: entityId, changes: ["new_entity_id": .string(new)])
            ) {
                failures.append(failure)
            }
        }
        return failures
    }

    /// Asks for a change and says what went wrong, `nil` once the server did it.
    private func failure(of request: RegistriesServerRequest) async -> String? {
        switch await registries(request) {
        case .success: nil
        case let .failure(error): error.message ?? ""
        }
    }
}
