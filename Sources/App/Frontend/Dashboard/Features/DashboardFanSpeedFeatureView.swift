import Shared
import SwiftUI

/// A fan's speed slider: the app's side of the frontend's `hui-fan-speed-card-feature`.
struct DashboardFanSpeedFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var control = DashboardControlValue()

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    /// The speeds a fan has buttons for, by how many it has with off among them: the frontend's
    /// `FAN_SPEEDS`. A fan with more has a slider.
    private static let speeds: [Int: [(name: String, icon: MaterialDesignIcons)]] = [
        2: [("off", .fanOffIcon), ("on", .fanIcon)],
        3: [("off", .fanOffIcon), ("low", .fanSpeed1Icon), ("high", .fanSpeed3Icon)],
        4: [("off", .fanOffIcon), ("low", .fanSpeed1Icon), ("medium", .fanSpeed2Icon), ("high", .fanSpeed3Icon)],
    ]

    var body: some View {
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        // A fan that is off reads as zero whatever speed it remembers.
        let percentage = state?.state == "on" ? (attributes["percentage"] as? NSNumber)?.doubleValue ?? 0 : 0
        let step = (attributes["percentage_step"] as? NSNumber)?.doubleValue ?? 1
        // A fan with a few speeds gets a button for each, as in the frontend; one with more gets
        // a slider. Off counts as one of them.
        let speeds = Self.speeds[Int((100 / max(step, 1)).rounded()) + 1]
        Group {
            if let speeds {
                HAControlSelect(
                    options: speeds.enumerated().map { index, speed in
                        HAControlSelectOption(
                            id: String(index),
                            label: ClimateControlState.displayName(forMode: speed.name),
                            icon: speed.icon
                        )
                    },
                    selection: Binding(
                        get: { String(Int((percentage / max(step, 1)).rounded())) },
                        set: { selected in
                            guard let index = selected.flatMap(Int.init) else {
                                return
                            }
                            context.callService(
                                domain: "fan",
                                service: "set_percentage",
                                entityId: entity.entityId,
                                data: ["percentage": .number(Double(index) * step)]
                            )
                        }
                    ),
                    hidesOptionLabels: true,
                    isDisabled: state == nil || state?.state == "unavailable",
                    tint: context.presenter.color(entity: state),
                    thickness: DashboardCardFeaturesView.height
                )
            } else {
                HAControlSlider(
                    value: Binding(
                        get: { control.value },
                        set: { newValue in
                            control.set(newValue) { value in
                                context.callService(
                                    domain: "fan",
                                    service: "set_percentage",
                                    entityId: entity.entityId,
                                    data: ["percentage": .number(value)]
                                )
                            }
                        }
                    ),
                    scale: HASliderScale(min: 0, max: 100, step: max(step, 1)),
                    showsHandle: state?.state == "on",
                    isDisabled: state == nil || state?.state == "unavailable",
                    tint: context.presenter.color(entity: state),
                    trackColor: context.presenter.color(entity: state),
                    thickness: DashboardCardFeaturesView.height
                )
            }
        }
        .onAppear { control.sync(percentage) }
        .onChange(of: percentage) { control.sync($0) }
    }
}

#Preview {
    DashboardFanSpeedFeatureView(entity: DashboardPreviewFixtures.context.states.observable(for: "fan.ceiling"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
