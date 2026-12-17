import Foundation

/// A port of the group helpers in the frontend's `src/data/group.ts` that the display of an
/// attribute reads.
public enum GroupMembers {
    /// The entity ids of the members of a group, or `nil` if the entity is not a group.
    ///
    /// Groups made by an integration list them in `group_entities`, the group integration in
    /// `entity_id`.
    public static func computeGroupMemberIds(_ stateObj: DisplayEntity) -> [String]? {
        let groupEntities = JSValue(stateObj.attributes[EntityAttributeName.groupEntities.rawValue])
        let ids = groupEntities.isNullish
            ? JSValue(stateObj.attributes[EntityAttributeName.entityId.rawValue])
            : groupEntities
        guard case let .array(array) = ids else {
            return nil
        }
        return array.compactMap { $0 as? String }
    }

    /// The registry entries of the members of a group that are in the group's own domain and have
    /// translations, or an empty list if the entity is not a group.
    public static func computeGroupMemberEntries(
        _ stateObj: DisplayEntity,
        _ entities: (String) -> EntityRegistryDisplayEntry?
    ) -> [EntityRegistryDisplayEntry] {
        let domain = stateObj.domain
        return (computeGroupMemberIds(stateObj) ?? [])
            .filter { EntityDomain.domain(ofEntityId: $0) == domain }
            .compactMap { entities($0) }
            .filter { !($0.translationKey ?? "").isEmpty && !($0.platform ?? "").isEmpty }
    }
}
