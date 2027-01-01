import Foundation

extension DashboardContext {
    /// What holding a card, a row or a badge runs: the `hold_action` its configuration gives it,
    /// when that is something to do. `nil` leaves a hold to whatever is under the finger.
    ///
    /// - Parameter entityId: the card's entity, for the actions that are about "this entity".
    func hold(_ action: HADashboardAction?, entityId: String? = nil) -> (() -> Void)? {
        guard let action, action.isActionable else {
            return nil
        }
        return { [weak self] in
            self?.run(action, entityId: entityId)
        }
    }
}
