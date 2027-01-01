import SwiftUI

/// A thermostat's target temperature with its minus and plus buttons: the app's side of the
/// frontend's `hui-target-temperature-card-feature`.
///
/// Only a single target is drawn. A thermostat set to a range (heat and cool at once) shows
/// nothing here and is set from its details.
struct DashboardTargetTemperatureFeatureView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    /// The frontend waits a second after the last press, so stepping five times is one call.
    @StateObject private var control = DashboardControlValue(delay: .seconds(1))
    @StateObject private var low = DashboardControlValue(delay: .seconds(1))
    @StateObject private var high = DashboardControlValue(delay: .seconds(1))

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    var body: some View {
        let state = entity.entity
        let attributes = state?.attributes.dictionary ?? [:]
        let number: (String) -> Double? = { key in
            (attributes[key] as? NSNumber)?.doubleValue
        }
        let target = number("temperature")
        let isWaterHeater = DashboardEntityState.domain(of: entity.entityId) == "water_heater"
        // The server's unit decides the step an entity without one of its own moves in.
        let unit = context.presenter.temperatureUnit
        let step = number("target_temp_step") ?? (unit.hasSuffix("F") ? 1 : 0.5)
        if let target {
            HAControlNumberButtons(
                value: Binding(
                    get: { control.value },
                    set: { newValue in
                        control.set(newValue) { value in
                            context.callService(
                                domain: isWaterHeater ? .waterHeater : .climate,
                                service: .setTemperature,
                                entityId: entity.entityId,
                                data: ["temperature": .number(value)]
                            )
                        }
                    }
                ),
                scale: HASliderScale(
                    min: number("min_temp") ?? ClimateControlState.defaultMinTemperature,
                    max: number("max_temp") ?? ClimateControlState.defaultMaxTemperature,
                    step: step
                ),
                unit: unit,
                fractionLength: step.rounded() == step ? 0 : 1,
                isDisabled: state?.state == "unavailable",
                height: DashboardCardFeaturesView.height
            )
            .onAppear { control.sync(target) }
            .onChange(of: target) { control.sync($0) }
        } else if let lowTarget = number("target_temp_low"), let highTarget = number("target_temp_high") {
            // A thermostat holding a range has two targets, side by side as in the frontend.
            let coldest = number("min_temp") ?? ClimateControlState.defaultMinTemperature
            let warmest = number("max_temp") ?? ClimateControlState.defaultMaxTemperature
            let send: () -> Void = {
                context.callService(
                    domain: .climate,
                    service: .setTemperature,
                    entityId: entity.entityId,
                    data: ["target_temp_low": .number(low.value), "target_temp_high": .number(high.value)]
                )
            }
            HStack(spacing: DesignSystem.Spaces.one) {
                HAControlNumberButtons(
                    value: Binding(get: { low.value }, set: { newValue in low.set(newValue) { _ in send() } }),
                    // The server takes no range that ends before it starts.
                    scale: HASliderScale(min: coldest, max: max(coldest, min(warmest, high.value)), step: step),
                    fractionLength: step.rounded() == step ? 0 : 1,
                    isDisabled: state?.state == "unavailable",
                    height: DashboardCardFeaturesView.height
                )
                HAControlNumberButtons(
                    value: Binding(get: { high.value }, set: { newValue in high.set(newValue) { _ in send() } }),
                    scale: HASliderScale(min: min(warmest, max(coldest, low.value)), max: warmest, step: step),
                    fractionLength: step.rounded() == step ? 0 : 1,
                    isDisabled: state?.state == "unavailable",
                    height: DashboardCardFeaturesView.height
                )
            }
            .onAppear {
                low.sync(lowTarget)
                high.sync(highTarget)
            }
            .onChange(of: lowTarget) { low.sync($0) }
            .onChange(of: highTarget) { high.sync($0) }
        }
    }
}

#Preview {
    DashboardTargetTemperatureFeatureView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "climate.living_room")
    )
    .padding()
    .environmentObject(DashboardPreviewFixtures.context)
}
