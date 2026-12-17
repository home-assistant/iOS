import Foundation

/// What the settings of an entity hold while they are edited: the fields of its entry in the
/// entity registry a user can change from the frontend's `entity-registry-settings-editor`.
public struct EntitySettingsDraft: Equatable {
    public var name: String
    public var icon: String
    public var entityId: String
    /// `nil` for no area of its own: the entity is then where its device is.
    public var areaId: String?
    public var isEnabled: Bool
    public var isVisible: Bool

    /// Who disabled the entity, when it was not the user: an integration or a device, which the
    /// user cannot overrule from here.
    public let disabledBy: String?

    /// - Parameter entry: the entity's registry entry, as `config/entity_registry/get` gives it.
    public init(entry: HADashboardValue) {
        self.name = entry["name"]?.stringValue ?? ""
        self.icon = entry["icon"]?.stringValue ?? ""
        self.entityId = entry["entity_id"]?.stringValue ?? ""
        self.areaId = entry["area_id"]?.stringValue
        self.disabledBy = entry["disabled_by"]?.stringValue
        self.isEnabled = disabledBy == nil
        self.isVisible = entry["hidden_by"]?.stringValue == nil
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

    /// The value the server takes for a switch a user set: `EntityRegistryEntry.disabled_by` and
    /// `hidden_by`.
    private static let byUser = "user"

    /// Whether the entity can be enabled and disabled here: it is enabled, or it was the user
    /// who disabled it.
    public var canChangeEnabled: Bool {
        disabledBy == nil || disabledBy == Self.byUser
    }

    /// What to send to `config/entity_registry/update` to turn `original` into this: only the
    /// fields that changed. A name or an icon left empty is taken back to the entity's own.
    public func changes(from original: EntitySettingsDraft) -> [String: HADashboardValue] {
        var changes: [String: HADashboardValue] = [:]
        let trimmed: (String) -> String = { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
        if trimmed(name) != trimmed(original.name) {
            changes["name"] = trimmed(name).isEmpty ? .null : .string(trimmed(name))
        }
        if trimmed(icon) != trimmed(original.icon) {
            changes["icon"] = trimmed(icon).isEmpty ? .null : .string(trimmed(icon))
        }
        if trimmed(entityId) != original.entityId, !trimmed(entityId).isEmpty {
            changes["new_entity_id"] = .string(trimmed(entityId))
        }
        if areaId != original.areaId {
            changes["area_id"] = areaId.map { .string($0) } ?? .null
        }
        if isEnabled != original.isEnabled {
            changes["disabled_by"] = isEnabled ? .null : .string(Self.byUser)
        }
        if isVisible != original.isVisible {
            changes["hidden_by"] = isVisible ? .null : .string(Self.byUser)
        }
        return changes
    }
}
