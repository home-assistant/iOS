import Foundation
import HAKit

/// The calendars of the calendar page: every `calendar` entity that is not unavailable nor
/// hidden, by entity id, each with the colour of its place (`getCalendars`).
public enum CalendarSources {
    /// The frontend's palette of `--color-<n>`.
    public static let colorCount = 54

    public static func calendars(
        entities: some Sequence<HAEntity>,
        presenter: DashboardEntityPresenter
    ) -> [CalendarSource] {
        entities
            .filter { entity in
                Domain(entityId: entity.entityId) == .calendar
                    && entity.state != Domain.State.unavailable.rawValue
                    && presenter.hass.entities[entity.entityId]?.isHidden != true
            }
            .sorted { $0.entityId < $1.entityId }
            .enumerated()
            .map { index, entity in
                CalendarSource(
                    entityId: entity.entityId,
                    name: presenter.name(entityId: entity.entityId, entity: entity),
                    colorIndex: index % colorCount + 1,
                    features: (entity.attributes.dictionary["supported_features"] as? NSNumber)?.intValue ?? 0
                )
            }
    }
}
