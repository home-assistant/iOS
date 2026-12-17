import Foundation
import HAKit

/// Which of its past an entity's details show: the line or band of what it read, and the list of
/// what it did. The rules of the frontend's `ha-more-info-info` and `ha-more-info-dialog`.
///
/// A domain whose details are a design of its own keeps both off its first screen and behind a
/// button; a number, which changes all the time, has no list of changes.
public enum EntityHistoryRules {
    /// How far back the frontend's dialog looks, in hours.
    public static let hours = 24

    /// `isNumericEntity`: a domain of numbers, or an entity with a unit or a state class.
    public static func isNumeric(_ entity: HAEntity) -> Bool {
        let attributes = entity.attributes.dictionary
        return Domain(entityId: entity.entityId)?.hasNumericState == true
            || attributes["unit_of_measurement"] != nil || attributes["state_class"] != nil
    }

    /// `computeShowHistoryComponent`, under the details of a domain without details of its own
    /// or, `onOwnScreen`, for any domain.
    public static func showsHistory(for entity: HAEntity, onOwnScreen: Bool = false) -> Bool {
        let domain = Domain(entityId: entity.entityId)
        return (onOwnScreen || domain?.hasOwnDetails != true) && domain?.hidesHistoryInDetails != true
    }

    /// `computeShowLogBookComponent`, under the same condition.
    public static func showsActivity(for entity: HAEntity, onOwnScreen: Bool = false) -> Bool {
        let domain = Domain(entityId: entity.entityId)
        guard onOwnScreen || domain?.hasOwnDetails != true, domain?.hidesHistoryInDetails != true else {
            return false
        }
        return domain?.isContinuous != true && !(domain == .sensor && isNumeric(entity))
    }

    /// `_shouldShowHistory`: whether an entity's details have a button to a screen of its history,
    /// which a domain with details of its own has when there is any history to show.
    public static func hasOwnScreen(for entity: HAEntity) -> Bool {
        Domain(entityId: entity.entityId)?.hasOwnDetails == true
            && (showsHistory(for: entity, onOwnScreen: true) || showsActivity(for: entity, onOwnScreen: true))
    }
}
