import Shared
import SwiftUI

/// The `thermostat` card: a climate entity's name over its dial, with the card's features under
/// it. The dial is the one an entity's details have, as in the frontend.
struct DashboardThermostatCardView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @StateObject private var target = DashboardControlValue(delay: .seconds(1))
    @StateObject private var low = DashboardControlValue(delay: .seconds(1))
    @StateObject private var high = DashboardControlValue(delay: .seconds(1))

    private let card: HADashboardThermostatCard

    init(card: HADashboardThermostatCard, entity: DashboardEntityObservable) {
        self.card = card
        self.entity = entity
    }

    var body: some View {
        let presenter = context.presenter
        let state = entity.entity
        let climate = ClimateControlState(
            state: state?.state ?? "unavailable",
            attributes: state?.attributes.dictionary ?? [:]
        )
        let unit = presenter.temperatureUnit
        let scale = HACircularSliderScale(
            min: climate.minTemperature,
            max: max(climate.maxTemperature, climate.minTemperature + climate.temperatureStep),
            step: climate.temperatureStep
        )
        let fractionLength = climate.temperatureStep.rounded() == climate.temperatureStep ? 0 : 1
        let isUnavailable = state == nil || state?.state == "unavailable"
        let isActive = climate.hvacMode != "off" && !isUnavailable
        let color = presenter.color(entity: state)
        let mode = ClimateHvacMode.localizedTitle(forMode: climate.hvacMode)
        // The measured temperature, under the target it is being brought to.
        let current = climate.currentTemperature.map { "\(DashboardEntityPresenter.format($0)) \(unit)" }
        let setTemperature: ([String: HADashboardValue]) -> Void = { data in
            context.callService(domain: "climate", service: "set_temperature", entityId: card.entity, data: data)
        }
        let sendRange: () -> Void = {
            setTemperature(["target_temp_low": .number(low.value), "target_temp_high": .number(high.value)])
        }
        HACard {
            VStack(spacing: DesignSystem.Spaces.one) {
                Text(
                    presenter.text(card.name, defaultParts: [], entityId: card.entity, entity: state)
                        ?? presenter.name(entityId: card.entity, entity: state)
                )
                .font(DesignSystem.Font.body)
                .lineLimit(1)
                .padding(.horizontal, DesignSystem.Spaces.five)
                .frame(maxWidth: .infinity)
                .overlay(alignment: .trailing) {
                    Button {
                        context.run(.moreInfo(entityId: card.entity))
                    } label: {
                        MaterialDesignIconsImage(icon: .dotsVerticalIcon, size: 24)
                            .foregroundStyle(.secondary)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(HADesignSystemEnvironment.current.strings.moreInformation)
                }
                if climate.supportsTargetTemperatureRange, climate.targetTemperatureLow != nil,
                   climate.targetTemperatureHigh != nil {
                    HAStateControlCircularSlider(
                        low: Binding(get: { low.value }, set: { newValue in low.set(newValue) { _ in sendRange() } }),
                        high: Binding(
                            get: { high.value },
                            set: { newValue in high.set(newValue) { _ in sendRange() } }
                        ),
                        scale: scale,
                        current: climate.currentTemperature,
                        lowColor: isActive ? FrontendColors.stateClimateHeatColor.color : .haDisabled,
                        highColor: isActive ? FrontendColors.stateClimateCoolColor.color : .haDisabled,
                        isInactive: !isActive,
                        isDisabled: isUnavailable,
                        label: mode,
                        secondary: current,
                        secondaryIcon: .thermometerIcon,
                        unit: unit,
                        fractionLength: fractionLength
                    )
                } else if climate.supportsTargetTemperature, climate.targetTemperature != nil {
                    HAStateControlCircularSlider(
                        value: Binding(
                            get: { target.value },
                            set: { newValue in
                                target.set(newValue) { setTemperature(["temperature": .number($0)]) }
                            }
                        ),
                        scale: scale,
                        mode: climate.hvacMode == "cool" ? .end : .start,
                        current: climate.currentTemperature,
                        color: color,
                        isInactive: !isActive,
                        isDisabled: isUnavailable,
                        label: mode,
                        secondary: current,
                        secondaryIcon: .thermometerIcon,
                        unit: unit,
                        fractionLength: fractionLength
                    )
                } else {
                    // Off, or a mode with nothing to set: the dial stays, around what it measures.
                    HAStateControlCircularSlider(
                        state: current ?? state.map(presenter.stateText),
                        scale: scale,
                        current: climate.currentTemperature,
                        color: color,
                        isInactive: !isActive,
                        isDisabled: isUnavailable,
                        label: mode
                    )
                }
                // The dial's step buttons hang below its frame, into the gap of its arc.
                Color.clear
                    .frame(height: DesignSystem.Spaces.two)
                DashboardCardFeaturesView(features: card.features, entity: entity)
            }
            .padding(DesignSystem.Spaces.two)
            .frame(maxWidth: .infinity)
        }
        .onAppear {
            target.sync(climate.targetTemperature ?? climate.minTemperature)
            low.sync(climate.targetTemperatureLow ?? climate.minTemperature)
            high.sync(climate.targetTemperatureHigh ?? climate.maxTemperature)
        }
        .onChange(of: climate.targetTemperature) { target.sync($0 ?? climate.minTemperature) }
        .onChange(of: climate.targetTemperatureLow) { low.sync($0 ?? climate.minTemperature) }
        .onChange(of: climate.targetTemperatureHigh) { high.sync($0 ?? climate.maxTemperature) }
    }
}

#Preview {
    DashboardCardView(card: DashboardPreviewFixtures.card(yaml: "type: thermostat\nentity: climate.living_room"))
        .padding()
        .environmentObject(DashboardPreviewFixtures.context)
}
