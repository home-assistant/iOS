import Foundation
import HAKit

/// What a group of entities is shown as in its details: the frontend's `more-info-group`.
public enum GroupRules {
    /// The ids of a group's members.
    public static func memberIds(of group: HAEntity) -> [String] {
        group.attributes.dictionary["entity_id"] as? [String] ?? []
    }

    /// The domain every member of a group shares, `nil` when they are of different kinds:
    /// `computeGroupDomain`.
    public static func memberDomain(of entityIds: [String]) -> Domain? {
        let domains = Set(entityIds.map(DashboardEntityState.domain(of:)))
        return domains.count == 1 ? domains.first.flatMap(Domain.init(rawValue:)) : nil
    }

    /// The member a group of one kind borrows its details from: the first that is in the state
    /// the group is in, else the first there is.
    public static func baseMember(of group: HAEntity, members: [HAEntity]) -> HAEntity? {
        members.first { $0.state == group.state } ?? members.first
    }

    /// A group of one kind as an entity of that kind: the base member's state and attributes
    /// under the group's own id, name and times, so that the kind's details work the whole group.
    /// `nil` for a group of several kinds, of groups, or with no member the home has.
    public static func entityAsMemberDomain(_ group: HAEntity, members: [HAEntity]) -> HAEntity? {
        guard let domain = memberDomain(of: memberIds(of: group)), domain != .group,
              let base = baseMember(of: group, members: members) else {
            return nil
        }
        var attributes = base.attributes.dictionary
        attributes["friendly_name"] = group.attributes.dictionary["friendly_name"]
        attributes["entity_id"] = memberIds(of: group)
        // An entity is made under its id's own domain, and only then said to be of another.
        guard var entity = try? HAEntity(
            entityId: group.entityId,
            state: base.state,
            lastChanged: group.lastChanged,
            lastUpdated: group.lastUpdated,
            attributes: attributes,
            context: group.context
        ) else {
            return nil
        }
        entity.domain = domain.rawValue
        return entity
    }
}
