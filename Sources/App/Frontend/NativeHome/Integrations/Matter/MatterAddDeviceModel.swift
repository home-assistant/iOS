import Foundation
import HADashboardPanelsKit

/// What the add Matter device dialog does between its steps (`dialog-matter-add-device`): it adds the
/// device, with its code or with the system's own set-up, waits for it in the device registry, and
/// saves what the user calls it, where it is and what it is.
@MainActor
final class MatterAddDeviceModel: ObservableObject {
    /// The steps as the pages they are on the stack.
    @Published private(set) var path = StepPath(MatterAddDeviceStep.main)
    @Published var code = ""
    /// That the device could not be added, or what was set could not be saved.
    @Published var error: String?
    /// Why the system did not take the Thread network: the user is asked whether to go on without.
    @Published var threadNetworkError: String?
    @Published private(set) var isSaving = false

    /// The device that was added, once the registry has it.
    @Published private(set) var device: ConfigDevice?
    /// The entity whose type can be set: a cover or a sensor of a kind with several types.
    @Published private(set) var mainEntity: RegistriesEntityEntry?
    @Published var name = ""
    @Published var areaId = ""
    @Published var deviceClass = ""

    private let host: any DashboardIntegrationsHost
    /// What is said when a device could not be added.
    var addingFailed = ""

    /// The Matter nodes and the devices the registry had when the dialog opened.
    private var knownNodes: Set<String>?
    private var knownDevices: Set<String> = []
    /// The entities there were then: an added node joins the device it was before, next to theirs.
    private var knownEntities: Set<String> = []
    private var deviceExisted = false
    /// Whether the system's set-up, started from the step for a new device, is still up.
    private var isSettingUp = false
    /// Counts the times a new device was started or left, so that one that was left goes no further.
    private var attempt = 0
    private var proposedName: String?

    init(host: any DashboardIntegrationsHost) {
        self.host = host
    }

    // MARK: Steps

    private(set) var step: MatterAddDeviceStep {
        get { path.last }
        set { path.go(to: newValue) }
    }

    func go(to step: MatterAddDeviceStep) {
        attempt += 1
        isSettingUp = false
        self.step = step
        code = ""
    }

    /// The user went back, and so many pages are left.
    func goBack(to count: Int) {
        go(to: path.step(at: count - 1))
    }

    // MARK: Adding

    /// Adds a device that is in another controller, by the code that gives. It is commissioned on the
    /// network only, as it is already on one. The step goes on once the registry has the device.
    func addWithCode() async {
        let saved = step
        step = .commissioning
        guard await rememberWhatIsHere() else {
            step = saved
            error = addingFailed
            return
        }
        switch await host.integrations(.matter(.commission(code: code, networkOnly: true))) {
        case .success:
            await lookForDevice()
        case .failure:
            step = saved
            error = addingFailed
        }
    }

    /// Adds a new device with the system's set-up (`startExternalCommissioning`), which is given the
    /// Thread network the server prefers.
    func addNew() async {
        guard host.canAddMatterDevices, !isSettingUp else {
            return
        }
        isSettingUp = true
        attempt += 1
        let current = attempt
        let isKnown = await rememberWhatIsHere()
        guard goesOn(current) else {
            return
        }
        guard isKnown else {
            error = addingFailed
            go(to: .main)
            return
        }
        let network = await threadNetwork()
        guard goesOn(current) else {
            return
        }
        let refused = await host.handOverThreadNetwork(network)
        guard goesOn(current) else {
            return
        }
        if let refused {
            threadNetworkError = refused
            return
        }
        await setUpNew()
    }

    /// Whether what is prepared is still wanted: not when the step or the dialog was left meanwhile.
    private func goesOn(_ current: Int) -> Bool {
        guard attempt == current else {
            return false
        }
        if Task.isCancelled {
            isSettingUp = false
            return false
        }
        return true
    }

    /// Goes on after the Thread network was refused, or goes back to the first step.
    func answerThreadNetworkError(goesOn: Bool) async {
        threadNetworkError = nil
        if goesOn {
            await setUpNew()
        } else {
            go(to: .main)
        }
    }

    private func setUpNew() async {
        let result = await host.addMatterDevice()
        isSettingUp = false
        if case let .success(name) = result {
            proposedName = name.flatMap { $0.isEmpty ? nil : $0 }
        }
        await lookForDevice()
        // A device that made it to the registry was added, whatever the set-up said of it.
        guard case .failure = result, device == nil else {
            return
        }
        error = addingFailed
        go(to: .main)
    }

    private func threadNetwork() async -> HADashboardValue? {
        guard host.context.hass.components.contains("thread"),
              case let .success(answer) = await host.integrations(.thread(.listDatasets)) else {
            return nil
        }
        let datasets = (answer["datasets"]?.arrayValue ?? []).compactMap(ThreadDataset.init(value:))
        guard let preferred = datasets.first(where: \.isPreferred),
              case let .success(credentials) = await host.integrations(
                  .thread(.datasetTLV(datasetId: preferred.datasetId))
              ) else {
            return nil
        }
        return MatterExternalCommissioning.payload(datasets: datasets) { _ in credentials["tlv"]?.stringValue }
    }

    // MARK: Waiting for the device

    /// Watches the device registry for a node it does not have yet, while the dialog is open
    /// (`watchForNewMatterDevice`).
    func watchDevices() async {
        // Listened to first, so that nothing is missed while the devices are read.
        let changes = host.events(ofType: "device_registry_updated")
        await rememberWhatIsHere()
        for await _ in changes {
            await rememberWhatIsHere()
            await lookForDevice()
            if device != nil {
                return
            }
        }
    }

    /// Keeps what the registries have before a device is added, once. A registry that could not be read
    /// is not one that has nothing: every device in it would be new.
    ///
    /// - Returns: Whether it is known what is here. A device added without that could not be told from
    ///   the ones that were.
    @discardableResult
    private func rememberWhatIsHere() async -> Bool {
        guard knownNodes == nil, let entities = await entities(), let devices = await devices(),
              knownNodes == nil else {
            return knownNodes != nil
        }
        knownNodes = Set(devices.flatMap(MatterExternalCommissioning.nodeIdentifiers))
        knownDevices = Set(devices.compactMap { $0["id"]?.stringValue })
        knownEntities = Set(entities.map(\.entityId))
        return true
    }

    /// Watches the entity registry for the added device's entities, which come after it.
    func watchEntities() async {
        for await _ in host.events(ofType: "entity_registry_updated") {
            if device != nil {
                await lookForMainEntity()
            }
            if mainEntity != nil {
                return
            }
        }
    }

    private func lookForDevice() async {
        if device == nil, let knownNodes, let devices = await devices() {
            // Asked twice at once, the first answer counts.
            if device == nil, let found = MatterExternalCommissioning.newDevice(
                in: devices,
                knownNodes: knownNodes,
                knownDevices: knownDevices
            ), let value = devices.first(where: { $0["id"]?.stringValue == found.id }) {
                deviceExisted = found.existed
                device = ConfigDevice(value: value)
                areaId = device?.areaId ?? ""
            }
        }
        // The system's set-up is still up over the dialog, and may give the device a name.
        guard let device, !isSettingUp, step != .deviceAdded else {
            return
        }
        // The name given there would rename a device that was here before.
        name = (deviceExisted ? nil : proposedName) ?? Self.name(of: device)
        step = .deviceAdded
        await lookForMainEntity()
    }

    private func lookForMainEntity() async {
        guard mainEntity == nil else {
            return
        }
        for entity in await addedEntities() where entity.entityCategory == nil {
            guard case let .success(value) = await host.registries(.entity(entityId: entity.entityId)),
                  let entry = RegistriesEntityEntry(value: value),
                  !Self.deviceClasses(for: entry).related.isEmpty else {
                continue
            }
            if mainEntity == nil {
                mainEntity = entry
                deviceClass = Self.deviceClass(of: entry)
            }
            return
        }
    }

    private func addedEntities() async -> [ConfigEntity] {
        await (entities() ?? []).filter { $0.deviceId == device?.id && !knownEntities.contains($0.entityId) }
    }

    private func devices() async -> [HADashboardValue]? {
        guard case let .success(value) = await host.config(.devices) else {
            return nil
        }
        return value.arrayValue ?? []
    }

    private func entities() async -> [ConfigEntity]? {
        guard case let .success(value) = await host.config(.entities) else {
            return nil
        }
        return (value.arrayValue ?? []).compactMap(ConfigEntity.init(value:))
    }

    // MARK: The added device

    /// Whether anything about the device was set, which finishing saves.
    var hasChanges: Bool {
        guard let device else {
            return false
        }
        return name != Self.name(of: device) || areaId != device.areaId ?? ""
            || mainEntity.map { deviceClass != Self.deviceClass(of: $0) } ?? false
    }

    /// The types to choose from, those of the same kind first; none for a device that has no such
    /// entity.
    var deviceClasses: (related: [String], others: [String]) {
        mainEntity.map(Self.deviceClasses) ?? ([], [])
    }

    /// Saves what was set (`_finishDeviceAdded`): the address of the device's page, or `nil` when
    /// something could not be saved, which is said.
    func finish(
        deviceNotSaved: (String) -> String,
        entityNotSaved: (String) -> String
    ) async -> String? {
        guard let device, !isSaving else {
            return nil
        }
        isSaving = true
        defer { isSaving = false }
        let isRenamed = name != Self.name(of: device)
        var changes: [String: HADashboardValue] = [:]
        if isRenamed {
            changes["name_by_user"] = name.isEmpty ? .null : .string(name)
        }
        if areaId != device.areaId ?? "" {
            changes["area_id"] = areaId.isEmpty ? .null : .string(areaId)
        }
        if !changes.isEmpty, case let .failure(failure) = await host.registries(
            .updateDevice(deviceId: device.id, changes: changes)
        ) {
            error = deviceNotSaved(failure.message ?? "")
            return nil
        }
        // Before the entities get other ids below.
        if let mainEntity, deviceClass != Self.deviceClass(of: mainEntity),
           case let .failure(failure) = await host.registries(.updateEntity(
               entityId: mainEntity.entityId,
               changes: ["device_class": deviceClass.isEmpty ? .null : .string(deviceClass)]
           )) {
            error = entityNotSaved(failure.message ?? "")
            return nil
        }
        if isRenamed, !name.isEmpty {
            await renameEntities()
        }
        return RegistriesRoute.device(deviceId: device.id).address
    }

    /// Gives the added entities the ids that go with the device's new name. The ones the device had
    /// before keep theirs, which automations may use.
    private func renameEntities() async {
        let added = await addedEntities().map(\.entityId)
        guard !added.isEmpty,
              case let .success(ids) = await host.registries(.automaticEntityIds(entityIds: added)) else {
            return
        }
        for (entityId, new) in ids.objectValue ?? [:] {
            if let new = new.stringValue, new != entityId {
                _ = await host.registries(.updateEntity(
                    entityId: entityId,
                    changes: ["new_entity_id": .string(new)]
                ))
            }
        }
    }

    private static func name(of device: ConfigDevice) -> String {
        device.nameByUser ?? device.name ?? ""
    }

    private static func deviceClass(of entity: RegistriesEntityEntry) -> String {
        entity.deviceClass ?? entity.originalDeviceClass ?? ""
    }

    /// The types an entity can be shown as; none when its own is the only one of its kind.
    private static func deviceClasses(for entity: RegistriesEntityEntry) -> (related: [String], others: [String]) {
        guard let domain = Domain(entityId: entity.entityId),
              EntityTypeOptions.options(for: domain, originalDeviceClass: deviceClass(of: entity)).related.count > 1 else {
            return ([], [])
        }
        let options = EntityTypeOptions.options(for: domain, originalDeviceClass: entity.originalDeviceClass)
        return options.related.isEmpty
            ? EntityTypeOptions.options(for: domain, originalDeviceClass: deviceClass(of: entity))
            : options
    }
}
