import SwiftUI

/// A timer's saved presets, each starting the timer for its duration, as a row of buttons or a
/// menu: the app's side of the frontend's `hui-timer-presets-card-feature`.
///
/// The presets are saved in the timer's settings. While they are read the row keeps its room; a
/// timer without any shows nothing.
struct DashboardTimerPresetsFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    private let feature: HADashboardCardFeature
    /// The timer's registry entry, `nil` until it has been read.
    @State private var entry: HADashboardValue??

    init(feature: HADashboardCardFeature, entity: DashboardEntityObservable) {
        self.feature = feature
        self.entity = entity
    }

    var body: some View {
        if let state = entity.entity, state.domain == Domain.timer.rawValue {
            let presets = TimerPresets.presets(entry: entry ?? nil)
            let isDisabled = state.state == Domain.State.unavailable.rawValue
            let locale = context.presenter.language
            let start: (Int) -> Void = { seconds in
                context.callService(
                    domain: .timer,
                    service: .start,
                    entityId: state.entityId,
                    data: TimerPresets.data(seconds: seconds)
                )
            }
            Group {
                if entry == nil {
                    Color.clear
                        .frame(height: DashboardCardFeaturesView.height)
                } else if presets.isEmpty {
                    EmptyView()
                } else if feature.style == .dropdown {
                    HAControlSelectMenu(
                        label: context.strings.timerPresets,
                        icon: .timerOutlineIcon,
                        options: presets.map { seconds in
                            HAControlSelectOption(
                                id: String(seconds),
                                label: TimerPresets.label(seconds: seconds, locale: locale)
                            )
                        },
                        selection: Binding(
                            get: { nil },
                            set: { value in
                                if let seconds = value.flatMap(Int.init) {
                                    start(seconds)
                                }
                            }
                        ),
                        showsArrow: true,
                        isDisabled: isDisabled
                    )
                    .frame(height: DashboardCardFeaturesView.height)
                } else {
                    HAControlButtonGroup(thickness: DashboardCardFeaturesView.height) {
                        ForEach(presets, id: \.self) { seconds in
                            let label = TimerPresets.label(seconds: seconds, locale: locale)
                            HAControlButton(title: label, isDisabled: isDisabled) {
                                start(seconds)
                            }
                            .accessibilityLabel(Text(context.strings.timerStartPreset(label)))
                        }
                    }
                }
            }
            .task(id: entity.entityId) {
                entry = await .some(context.loadEntitySettings(entity.entityId))
            }
        }
    }
}

#Preview {
    DashboardTimerPresetsFeatureView(
        feature: HADashboardCardFeature(type: "timer-presets"),
        entity: DashboardPreviewFixtures.context.states.observable(for: "timer.laundry")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
