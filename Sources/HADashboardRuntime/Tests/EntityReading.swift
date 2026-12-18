@testable import HADashboardRuntime
import HAKit

/// What the dashboards say about one entity: its name, its state in words, whether it is on, and
/// the colour it takes.
struct EntityReading {
    let entityId: String
    let name: String
    let state: String
    let isActive: Bool
    let color: DashboardEntityColor

    @MainActor
    init(_ entity: HAEntity, presenter: DashboardEntityPresenter) {
        self.entityId = entity.entityId
        self.name = presenter.name(entityId: entity.entityId, entity: entity)
        self.state = presenter.stateText(entity)
        self.isActive = presenter.isActive(entity)
        self.color = presenter.themedColor(entity: entity)
    }
}
