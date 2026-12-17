import Foundation

/// What the settings of an entity hold while they are edited: the fields of its entry in the
/// entity registry a user can change from the frontend's `entity-registry-settings-editor`, and
/// that editor's rules for what is shown and what is sent.
public struct EntitySettingsDraft: Equatable {
    /// What the entity is called. It starts as the name the user gave it, or the one its
    /// integration gives it.
    public var name: String
    public var icon: String
    public var entityId: String
    /// `nil` for no area of its own: the entity is then where its device is.
    public var areaId: String?
    public var isEnabled: Bool
    public var isVisible: Bool
    /// Whether the entity stands for its device's main function and so has no name of its own.
    /// Only an entity of a device can be one.
    public var isMainEntity: Bool
    /// What the entity is shown as, where the user picked something other than what its
    /// integration says: the entry's `device_class`. `nil` leaves it to the integration.
    public var deviceClass: String?
    /// The unit a sensor or a number is shown in.
    public var unitOfMeasurement: String?
    /// How many decimals a sensor is shown with. `nil` leaves it to the integration.
    public var precision: Int?

    /// Who disabled the entity, when it was not the user: an integration or a device, which the
    /// user cannot overrule from here.
    public let disabledBy: String?
    /// The name the entity's integration gives it, which an empty name goes back to.
    public let originalName: String
    /// What the entity's integration says it is: `original_device_class`.
    public let originalDeviceClass: String?
    /// How many decimals the integration suggests for a sensor.
    public let suggestedPrecision: Int?
    public let hasDevice: Bool
    public let platform: String?
    public let configEntryId: String?

    /// The name as the entry holds it, `nil` when the user gave none.
    private let entryName: String?
    private let entryDeviceClass: String?
    private let entryPrecision: Int?
    /// The unit the entity reports now, which the unit starts as.
    private let stateUnitOfMeasurement: String?
    /// The options the entry keeps for the entity's own domain, which a changed option is sent
    /// back among.
    private let domainOptions: [String: HADashboardValue]
    /// Whether a main entity had an area of its own when its settings were opened: it keeps it
    /// until the main-entity switch is touched.
    private var mainEntityHadOwnArea: Bool

    /// - Parameters:
    ///   - entry: the entity's registry entry, as `config/entity_registry/get` gives it.
    ///   - unitOfMeasurement: the unit the entity's state has now.
    public init(entry: HADashboardValue, unitOfMeasurement: String? = nil) {
        let text: (String) -> String? = { key in entry[key]?.stringValue }
        self.entityId = text("entity_id") ?? ""
        self.entryName = text("name")
        self.originalName = entry["original_name"].flatMap { $0.stringValue ?? $0.doubleValue.map { "\($0)" } } ?? ""
        self.name = entryName.flatMap { $0.isEmpty ? nil : $0 } ?? originalName
        self.icon = text("icon") ?? ""
        self.areaId = text("area_id")
        self.disabledBy = text("disabled_by")
        self.isEnabled = disabledBy == nil
        self.isVisible = text("hidden_by") == nil
        self.hasDevice = text("device_id") != nil
        self.platform = text("platform")
        self.configEntryId = text("config_entry_id")
        self.entryDeviceClass = text("device_class")
        self.deviceClass = entryDeviceClass
        self.originalDeviceClass = text("original_device_class").flatMap { $0.isEmpty ? nil : $0 }
        let domain = DashboardEntityState.domain(of: entityId)
        self.domainOptions = entry["options"]?[domain]?.objectValue ?? [:]
        let sensorOptions = entry["options"]?[Domain.sensor.rawValue]
        self.entryPrecision = sensorOptions?["display_precision"]?.intValue
        self.precision = entryPrecision
        self.suggestedPrecision = sensorOptions?["suggested_display_precision"]?.intValue
        self.stateUnitOfMeasurement = unitOfMeasurement
        self.unitOfMeasurement = unitOfMeasurement
        // `computeEntityEntryName`: the user's name, else the integration's.
        let ownName = entryName ?? (originalName.isEmpty ? nil : originalName)
        self.isMainEntity = hasDevice && (ownName ?? "").isEmpty
        self.mainEntityHadOwnArea = isMainEntity && areaId != nil
    }

    /// The part of the entity's id that says what kind of entity it is, with its dot: `light.`.
    /// It is not the user's to change.
    public var domainPrefix: String {
        entityId.split(separator: ".", maxSplits: 1).first.map { "\($0)." } ?? ""
    }

    /// The part of the entity's id after its domain, which is the part a user can change.
    public var objectId: String {
        get {
            entityId.split(separator: ".", maxSplits: 1, omittingEmptySubsequences: false).dropFirst().first
                .map(String.init) ?? ""
        }
        set {
            entityId = domainPrefix + newValue
        }
    }

    private var domain: Domain? {
        Domain(entityId: entityId)
    }

    // MARK: - The name and the main entity

    /// Makes the entity its device's main entity, or gives it a name of its own again:
    /// `_mainEntityChanged`.
    public mutating func setMainEntity(_ isMainEntity: Bool) {
        self.isMainEntity = isMainEntity
        mainEntityHadOwnArea = false
    }

    /// Whether the name is one the user gave, which can be taken back to the integration's.
    public var canRestoreName: Bool {
        name != originalName
    }

    /// Takes the name back to the one the integration gives: `_restoreName`. An entity of a
    /// device whose integration gives it none becomes the device's main entity.
    public mutating func restoreName() {
        name = originalName
        if hasDevice, originalName.isEmpty {
            isMainEntity = true
        }
    }

    /// The name to save: `_computeName`. `nil` leaves the name to the integration, and an empty
    /// one says that the entity has none where its integration would give it one.
    var computedName: String? {
        if hasDevice, isMainEntity {
            let ownName = entryName ?? (originalName.isEmpty ? nil : originalName)
            if (ownName ?? "").isEmpty {
                return entryName
            }
            return originalName.isEmpty ? nil : ""
        }
        let trimmed = name.trimmingCharacters(in: .whitespacesAndNewlines)
        return !trimmed.isEmpty && trimmed != originalName ? trimmed : nil
    }

    /// Whether the entity has a name of its own, as opposed to its device's: `_hasOwnName`.
    public var hasOwnName: Bool {
        if hasDevice, isMainEntity {
            return false
        }
        return !(computedName ?? originalName).isEmpty
    }

    // MARK: - The area

    /// Whether the entity is where its device is and cannot be anywhere else: a main entity
    /// always is. `_useDeviceArea`.
    public var mustUseDeviceArea: Bool {
        hasDevice && !hasOwnName && !mainEntityHadOwnArea
    }

    var computedAreaId: String? {
        mustUseDeviceArea ? nil : areaId
    }

    // MARK: - Type, unit and precision

    /// The value the server takes for a switch a user set: `EntityRegistryEntry.disabled_by` and
    /// `hidden_by`.
    private static let byUser = "user"

    /// Whether the entity can be enabled and disabled here: it is enabled, or it was the user
    /// who disabled it.
    public var canChangeEnabled: Bool {
        disabledBy == nil || disabledBy == Self.byUser
    }

    /// What the entity is: what the user picked, or what its integration says.
    public var effectiveDeviceClass: String? {
        deviceClass ?? originalDeviceClass
    }

    /// Whether what the entity is shown as can be picked: a cover or a binary sensor. A template
    /// binary sensor set up from the interface has its type in its own options instead.
    public var showsType: Bool {
        guard let domain, EntityTypeOptions.classes[domain] != nil else {
            return false
        }
        return !(domain == .binarySensor && platform == "template" && configEntryId != nil)
    }

    /// Whether a unit can be picked from `convertibleUnits`: a sensor or a number that says what
    /// it measures, in a unit the server can convert.
    public func showsUnit(convertibleUnits: [String]) -> Bool {
        guard domain == .sensor || domain == .number, effectiveDeviceClass != nil,
              let unit = stateUnitOfMeasurement else {
            return false
        }
        return convertibleUnits.contains(unit)
    }

    /// The device classes of a sensor whose state is not a number.
    private static let nonNumericSensorClasses: Set<String> = ["date", "enum", "timestamp", "uptime"]

    /// Whether the number of decimals can be picked: a sensor that is a number.
    ///
    /// - Parameter attributes: the entity's state attributes.
    public func showsPrecision(attributes: [String: Any]) -> Bool {
        guard domain == .sensor else {
            return false
        }
        let isNumericClass = effectiveDeviceClass.map { !Self.nonNumericSensorClasses.contains($0) } ?? false
        return isNumericClass || attributes["unit_of_measurement"] != nil || attributes["state_class"] != nil
    }

    /// The numbers of decimals offered: `PRECISIONS`.
    public static let precisions = Array(0 ... 6)

    // MARK: - What is sent

    /// What to send to `config/entity_registry/update` to turn `original` into this: only the
    /// fields that changed.
    public func changes(from original: EntitySettingsDraft) -> [String: HADashboardValue] {
        var changes: [String: HADashboardValue] = [:]
        let trimmed: (String) -> String = { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        if computedName != original.computedName {
            changes["name"] = computedName.map { .string($0) } ?? .null
        }
        if trimmed(icon) != trimmed(original.icon) {
            changes["icon"] = trimmed(icon).isEmpty ? .null : .string(trimmed(icon))
        }
        if trimmed(entityId) != original.entityId, !trimmed(entityId).isEmpty {
            changes["new_entity_id"] = .string(trimmed(entityId))
        }
        if computedAreaId != original.computedAreaId {
            changes["area_id"] = computedAreaId.map { .string($0) } ?? .null
        }
        if isEnabled != original.isEnabled {
            changes["disabled_by"] = isEnabled ? .null : .string(Self.byUser)
        }
        if isVisible != original.isVisible {
            changes["hidden_by"] = isVisible ? .null : .string(Self.byUser)
        }
        if deviceClass != original.deviceClass {
            changes["device_class"] = deviceClass.map { .string($0) } ?? .null
        }
        // A domain's options are sent whole, the changed ones among the ones it had.
        var options = domainOptions
        var hasOptionChanges = false
        if domain == .sensor || domain == .number, unitOfMeasurement != original.unitOfMeasurement {
            options["unit_of_measurement"] = unitOfMeasurement.map { .string($0) }
            hasOptionChanges = true
        }
        if domain == .sensor, precision != original.precision {
            options["display_precision"] = precision.map { .number(Double($0)) }
            hasOptionChanges = true
        }
        if hasOptionChanges, let domain {
            changes["options_domain"] = .string(domain.rawValue)
            changes["options"] = .object(options)
        }
        return changes
    }
}
