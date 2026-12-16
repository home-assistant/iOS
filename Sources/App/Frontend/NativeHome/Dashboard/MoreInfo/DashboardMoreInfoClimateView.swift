import HAKit
import Shared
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
        let climate = ClimateControlState(entity: entity)
        let unit = context.presenter.temperatureUnit
        let isUnavailable = entity.state == "unavailable"
        let call: (String, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: "climate", service: service, entityId: entity.entityId, data: data)
        }
        let sendRange: () -> Void = {
            call("set_temperature", ["target_temp_low": .number(low.value), "target_temp_high": .number(high.value)])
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
                            target.set(newValue) { call("set_temperature", ["temperature": .number($0)]) }
                        }
                    ),
                    mode: climate.hvacMode == "cool" ? .end : .start
                )
            }
            return .none(state: context.presenter.stateText(entity))
        }()
        let select: (String, String, MaterialDesignIcons, [String], String?, @escaping (String) -> Void)
            -> HAMoreInfoSelect = { id, label, icon, options, current, set in
                HAMoreInfoSelect(
                    id: id,
                    label: label,
                    icon: icon,
                    options: options.map { option in
                        HAControlSelectOption(
                            id: option,
                            label: id == "mode" ? ClimateHvacMode.localizedTitle(forMode: option)
                                : ClimateControlState.displayName(forMode: option)
                        )
                    },
                    selection: Binding(
                        get: { current },
                        set: { option in
                            if let option {
                                set(option)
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
                        label: L10n.NativeHome.MoreInfo.currentTemperature,
                        value: "\(DashboardEntityPresenter.format($0)) \(unit)"
                    )
                },
                climate.currentHumidity.map {
                    HAMoreInfoReading(
                        label: L10n.NativeHome.MoreInfo.currentHumidity,
                        value: "\(DashboardEntityPresenter.format($0))%"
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
            action: Self.actionText(climate),
            isActive: climate.hvacMode != "off",
            isUnavailable: isUnavailable,
            selects: [
                climate.supportsHvacModes ? select(
                    "mode", L10n.NativeHome.MoreInfo.mode, .thermostatIcon, climate.hvacModes, climate.hvacMode
                ) { call("set_hvac_mode", ["hvac_mode": .string($0)]) } : nil,
                climate.supportsPresetMode ? select(
                    "preset", L10n.NativeHome.MoreInfo.preset, .tuneVariantIcon, climate.presetModes, climate.presetMode
                ) { call("set_preset_mode", ["preset_mode": .string($0)]) } : nil,
                climate.supportsFanMode ? select(
                    "fan", L10n.NativeHome.MoreInfo.fanMode, .fanIcon, climate.fanModes, climate.fanMode
                ) { call("set_fan_mode", ["fan_mode": .string($0)]) } : nil,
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
    private static func actionText(_ climate: ClimateControlState) -> String {
        switch climate.hvacAction {
        case "idle":
            return CoreStrings.componentClimateEntityComponentStateAttributesHvacActionStateIdle
        case "off":
            return CoreStrings.componentClimateEntityComponentStateAttributesHvacActionStateOff
        case let action?:
            return ClimateControlState.displayName(forMode: action)
        case nil:
            return ClimateHvacMode.localizedTitle(forMode: climate.hvacMode)
        }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("climate.living_room") {
        DashboardMoreInfoClimateView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
