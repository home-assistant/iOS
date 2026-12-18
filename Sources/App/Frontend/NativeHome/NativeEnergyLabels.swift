import HADashboardUI
import Shared

/// Writes the names the energy runtime leaves as labels: a statistic by its entity's name or its
/// metadata, a device by its device's name, the frontend's phrases around them.
@MainActor
struct NativeEnergyLabels {
    let context: DashboardContext
    /// The names the recorder keeps for statistics, by statistic.
    let metadata: [String: (name: String?, unit: String?)]

    func text(_ label: EnergyLabel) -> String {
        switch label {
        case let .statistic(id):
            return entityName(id) ?? metadata[id]?.name ?? id
        case let .device(id):
            let device = context.hass.entities[id]?.deviceId.flatMap { context.hass.devices[$0] }
            return device?.displayName ?? entityName(id) ?? metadata[id]?.name ?? id
        case let .name(name):
            return name
        case .locationName:
            return L10n.NativeHome.Energy.home
        case let .phrase(phrase):
            return phrase.text(name: nil)
        case let .phrased(phrase, name):
            return phrase.text(name: text(name))
        case let .suffixed(name, phrase):
            return phrase.text(name: text(name))
        }
    }

    private func entityName(_ id: String) -> String? {
        context.states.entity(id).map { context.presenter.name(entityId: id, entity: $0) }
    }
}
