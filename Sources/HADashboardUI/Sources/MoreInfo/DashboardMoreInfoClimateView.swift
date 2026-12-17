import HAKit
import SwiftUI

/// The details of a thermostat: its dial, what it reads, and its modes. The app's side of the
/// frontend's `more-info-climate`.
struct DashboardMoreInfoClimateView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var target = DashboardControlValue(delay: .seconds(1))
    @StateObject private var low = DashboardControlValue(delay: .seconds(1))
    @StateObject private var high = DashboardControlValue(delay: .seconds(1))

    let entity: HAEntity
    let now: Date

    var body: some View {
        let climate = ClimateControlState(state: entity.state, attributes: entity.attributes.dictionary)
        let unit = context.presenter.temperatureUnit
        let isUnavailable = entity.state == "unavailable"
        let call: (Service, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: .climate, service: service, entityId: entity.entityId, data: data)
        }
        let sendRange: () -> Void = {
            call(.setTemperature, ["target_temp_low": .number(low.value), "target_temp_high": .number(high.value)])
        }
        let dial: HAMoreInfoClimate.Target = {
            if climate.supportsTargetTemperatureRange, climate.targetTemperatureLow != nil,
               climate.targetTemperatureHigh != nil {
                return .range(
                    low: Binding(get: { low.value }, set: { newValue in low.set(newValue) { _ in sendRange() } }),
                    high: Binding(get: { high.value }, set: { newValue in high.set(newValue) { _ in sendRange() } })
                )
            }
            if climate.supportsTargetTemperature, climate.targetTemperature != nil {
                return .single(
                    Binding(
                        get: { target.value },
                        set: { newValue in
                            target.set(newValue) { call(.setTemperature, ["temperature": .number($0)]) }
                        }
                    ),
                    mode: climate.hvacMode == "cool" ? .end : .start
                )
            }
            return .none(state: context.presenter.stateText(entity))
        }()
        let presenter = context.presenter
        // One of the pickers under the dial: the options of an attribute, each named as the
        // server's translations name it.
        let select: (String, MaterialDesignIcons, [String], String?, Service) -> HAMoreInfoSelect = {
            attribute, icon, options, current, service in
            HAMoreInfoSelect(
                id: attribute,
                label: presenter.attributeName(attribute, of: entity),
                icon: icon,
                options: options.map {
                    HAControlSelectOption(id: $0, label: presenter.attributeText(attribute, of: entity, value: $0))
                },
                selection: Binding(
                    get: { current },
                    set: { option in
                        if let option {
                            call(service, [attribute: .string(option)])
                        }
                    }
                ),
                isDisabled: isUnavailable
            )
        }
        HAMoreInfoClimate(
            readings: [
                climate.currentTemperature.map {
                    HAMoreInfoReading(
                        label: context.strings.currentTemperature,
                        value: "\(context.presenter.format($0)) \(unit)"
                    )
                },
                climate.currentHumidity.map {
                    HAMoreInfoReading(
                        label: context.strings.currentHumidity,
                        value: "\(context.presenter.format($0))%"
                    )
                },
            ].compactMap { $0 },
            target: dial,
            scale: HACircularSliderScale(
                min: climate.minTemperature,
                max: max(climate.maxTemperature, climate.minTemperature + climate.temperatureStep),
                step: climate.temperatureStep
            ),
            current: climate.currentTemperature,
            unit: unit,
            fractionLength: climate.temperatureStep.rounded() == climate.temperatureStep ? 0 : 1,
            color: context.presenter.color(entity: entity),
            action: actionText(climate),
            actionColor: actionColor(climate),
            isActive: climate.hvacMode != "off",
            isUnavailable: isUnavailable,
            selects: [
                climate.supportsHvacModes ? HAMoreInfoSelect(
                    id: "hvac_mode",
                    label: context.strings.mode,
                    icon: ClimateHvacMode.icon(forMode: climate.hvacMode),
                    options: climate.hvacModes.map {
                        HAControlSelectOption(
                            id: $0,
                            label: presenter.stateName($0, of: entity),
                            icon: ClimateHvacMode.icon(forMode: $0)
                        )
                    },
                    selection: Binding(
                        get: { climate.hvacMode },
                        set: { mode in
                            if let mode {
                                call(.setHvacMode, ["hvac_mode": .string(mode)])
                            }
                        }
                    ),
                    isDisabled: isUnavailable
                ) : nil,
                climate.supportsPresetMode ? select(
                    "preset_mode", .tuneVariantIcon, climate.presetModes, climate.presetMode, .setPresetMode
                ) : nil,
                climate.supportsFanMode ? select(
                    "fan_mode", .fanIcon, climate.fanModes, climate.fanMode, .setFanMode
                ) : nil,
                climate.supportsSwingMode ? select(
                    "swing_mode", .arrowOscillatingIcon, climate.swingModes, climate.swingMode, .setSwingMode
                ) : nil,
            ].compactMap { $0 }
        )
        .onAppear {
            target.sync(climate.targetTemperature ?? climate.minTemperature)
            low.sync(climate.targetTemperatureLow ?? climate.minTemperature)
            high.sync(climate.targetTemperatureHigh ?? climate.maxTemperature)
        }
        .onChange(of: climate.targetTemperature) { target.sync($0 ?? climate.minTemperature) }
        .onChange(of: climate.targetTemperatureLow) { low.sync($0 ?? climate.minTemperature) }
        .onChange(of: climate.targetTemperatureHigh) { high.sync($0 ?? climate.maxTemperature) }
    }

    /// What the thermostat is doing, or its mode when it does not say.
    /// The colour of what the thermostat is doing, which is its mode's. `nil` while it does
    /// nothing, or is switched off.
    private func actionColor(_ climate: ClimateControlState) -> Color? {
        guard let action = climate.hvacAction.flatMap(HvacAction.init(rawValue:)), action.isWorking,
              EntityStateActivity.isActive(entityId: entity.entityId, state: entity.state) else {
            return nil
        }
        return EntityStateColor.properties(entityId: entity.entityId, state: action.mode, attributes: [:])?
            .lazy.compactMap { FrontendColors(rawValue: $0)?.color }.first
    }

    private func actionText(_ climate: ClimateControlState) -> String {
        climate.hvacAction.map(context.strings.hvacActionName) ?? context.strings.hvacModeName(climate.hvacMode)
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("climate.living_room") {
        DashboardMoreInfoClimateView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
