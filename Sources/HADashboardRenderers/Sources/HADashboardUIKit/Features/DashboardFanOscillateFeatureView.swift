import SwiftUI

/// A fan's oscillation, on or off, as two icons to pick from: the app's side of the frontend's
/// `hui-fan-oscillate-card-feature`.
///
/// The choice shows at once and goes back if the fan does not follow.
struct DashboardFanOscillateFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    /// The choice made and not yet confirmed by the fan.
    @State private var pending: FanOscillation?

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, FanOscillation.supports(state) {
            let current = FanOscillation(state)
            HAControlSelect(
                options: FanOscillation.allCases.map { choice in
                    HAControlSelectOption(
                        id: choice.rawValue,
                        label: choice.isOscillating ? context.strings.yes : context.strings.no,
                        icon: choice.icon
                    )
                },
                selection: Binding(
                    get: { (pending ?? current).rawValue },
                    set: { value in
                        guard let choice = value.flatMap(FanOscillation.init(rawValue:)),
                              choice != pending ?? current else {
                            return
                        }
                        pending = choice
                        context.callService(
                            domain: .fan,
                            service: .oscillate,
                            entityId: state.entityId,
                            data: choice.data
                        )
                    }
                ),
                hidesOptionLabels: true,
                isDisabled: state.state == Domain.State.unavailable.rawValue,
                tint: context.presenter.color(entity: state),
                thickness: DashboardCardFeaturesView.height,
                padding: .zero
            )
            .accessibilityLabel(Text(context.strings.fanOscillate))
            .onChange(of: current) { _ in
                pending = nil
            }
            .dashboardPendingChoice($pending)
        }
    }
}

#Preview {
    DashboardFanOscillateFeatureView(entity: DashboardPreviewFixtures.context.states.observable(for: "fan.ceiling"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
