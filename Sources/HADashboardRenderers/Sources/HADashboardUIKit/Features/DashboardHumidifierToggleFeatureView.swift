import SwiftUI

/// A humidifier's power, off or on, as two icons to pick from: the app's side of the frontend's
/// `hui-humidifier-toggle-card-feature`.
///
/// The choice shows at once and goes back if the humidifier does not follow.
struct DashboardHumidifierToggleFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    /// The state chosen and not yet reached.
    @State private var pending: HumidifierPower?

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, HumidifierPower.supports(state) {
            HAControlSelect(
                options: HumidifierPower.allCases.map { power in
                    HAControlSelectOption(
                        id: power.rawValue,
                        label: context.presenter.stateName(power.rawValue, of: state),
                        icon: power.icon
                    )
                },
                selection: Binding(
                    get: { pending?.rawValue ?? state.state },
                    set: { value in
                        guard let power = value.flatMap(HumidifierPower.init(rawValue:)),
                              power.rawValue != pending?.rawValue ?? state.state else {
                            return
                        }
                        pending = power
                        context.callService(domain: .humidifier, service: power.service, entityId: state.entityId)
                    }
                ),
                hidesOptionLabels: true,
                isDisabled: state.state == Domain.State.unavailable.rawValue,
                tint: context.presenter.color(entity: state),
                thickness: DashboardCardFeaturesView.height,
                padding: .zero
            )
            .accessibilityLabel(Text(context.strings.humidifierState))
            .onChange(of: state.state) { _ in
                pending = nil
            }
            .dashboardPendingChoice($pending)
        }
    }
}

#Preview {
    DashboardHumidifierToggleFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "humidifier.bedroom")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
