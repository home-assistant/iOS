import HAKit

public extension DashboardEntityPresenter {
    /// The colour of an entity as if it were in another state: the frontend's
    /// `stateColorCss(stateObj, state)`, which a valve's open and close buttons are filled with.
    func themedColor(entity: HAEntity, inState state: String) -> DashboardEntityColor {
        let isActive = EntityStateActivity.isActive(entityId: entity.entityId, state: state)
        return DashboardEntityColor(
            isActive: isActive,
            themeVariables: EntityStateColor.properties(
                entityId: entity.entityId,
                state: state,
                attributes: entity.attributes.dictionary
            ) ?? [],
            fallback: isActive ? .icon : .inactive
        )
    }

    /// The colour of an entity in the state it is in, with its domain's colour at rest replaced by
    /// its colour in another state: what the position features set
    /// `--state-cover-inactive-color` and `--state-valve-inactive-color` to, so that the slider of
    /// a closed cover is not grey, as if it could not be used.
    func themedColor(entity: HAEntity, inactiveAs state: String) -> DashboardEntityColor {
        var color = themedColor(entity: entity)
        let inactive = "--state-\(entity.domain)-inactive-color"
        guard let index = color.themeVariables.firstIndex(of: inactive) else {
            return color
        }
        let replacement = themedColor(entity: entity, inState: state)
        color.themeVariables = Array(color.themeVariables[..<index]) + replacement.themeVariables
        color.fallback = replacement.fallback
        return color
    }
}
