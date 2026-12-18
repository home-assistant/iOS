import HADashboardRuntime
import HAKit

/// What the entity rules say about one entity: the name and state a card writes, whether it
/// counts as on, and the theme variables its colour is looked up in.
struct EntitySummary: Identifiable {
    let id: String
    let name: String
    let state: String
    let isActive: Bool
    let context: String?
    let colorVariables: [String]

    @MainActor
    init(entity: HAEntity, presenter: DashboardEntityPresenter) {
        self.id = entity.entityId
        self.name = presenter.name(entityId: entity.entityId, entity: entity)
        self.state = presenter.stateText(entity)
        self.isActive = presenter.isActive(entity)
        let entityContext = presenter.hass.context(of: entity.entityId)
        let places = [entityContext.area?.name, entityContext.device?.displayName].compactMap { $0 }
        self.context = places.isEmpty ? nil : places.joined(separator: " ▸ ")
        self.colorVariables = presenter.themedColor(entity: entity).themeVariables
    }
}
