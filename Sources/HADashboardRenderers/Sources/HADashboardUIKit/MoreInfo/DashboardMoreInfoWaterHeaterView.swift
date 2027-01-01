import HAKit
import SwiftUI

/// The details of a water heater: what the tank reads, the temperature it heats to, and how it
/// runs. The app's side of the frontend's `more-info-water_heater`.
struct DashboardMoreInfoWaterHeaterView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var target = DashboardControlValue()

    let entity: HAEntity

    /// The range the frontend gives a heater that does not say its own, in °C.
    private static let defaultRange = 43.0 ... 60.0
    private static let fahrenheit = "°F"

    var body: some View {
        let presenter = context.presenter
        let attributes = DashboardEntityAttributes(entity)
        let features = attributes.supportedFeatures
        let isUnavailable = entity.state == Domain.State.unavailable.rawValue
        let temperature = attributes.number("temperature")
        let minimum = attributes.number("min_temp") ?? Self.defaultRange.lowerBound
        let maximum = attributes.number("max_temp") ?? Self.defaultRange.upperBound
        // A heater that does not say how finely it is set moves by half a degree, or by one in
        // Fahrenheit.
        let step = attributes.number("target_temp_step")
            ?? (presenter.temperatureUnit == Self.fahrenheit ? 1 : 0.5)
        let call: (Service, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: .waterHeater, service: service, entityId: entity.entityId, data: data)
        }
        HAMoreInfoWaterHeater(
            readings: attributes.number("current_temperature") == nil ? [] : [
                HAMoreInfoReading(
                    label: presenter.attributeName("current_temperature", of: entity),
                    value: presenter.attributeText("current_temperature", of: entity)
                ),
            ],
            target: WaterHeaterFeature.targetTemperature.isSupported(by: features) && temperature != nil
                ? Binding(
                    get: { target.value },
                    set: { newValue in
                        target.set(newValue) { call(.setTemperature, ["temperature": .number($0)]) }
                    }
                )
                : nil,
            state: presenter.stateText(entity),
            targetLabel: context.strings.waterHeaterTarget,
            scale: HACircularSliderScale(min: minimum, max: max(maximum, minimum + step), step: step),
            current: attributes.number("current_temperature"),
            unit: presenter.temperatureUnit,
            fractionLength: step.rounded() == step ? 0 : 1,
            color: presenter.color(entity: entity),
            isActive: entity.state != Domain.State.off.rawValue,
            isUnavailable: isUnavailable,
            selects: selects(attributes: attributes, features: features, isDisabled: isUnavailable, call: call)
        )
        .onAppear { target.sync(temperature ?? minimum) }
        .onChange(of: temperature) { target.sync($0 ?? minimum) }
    }

    /// The pickers under the dial: how the heater runs, and whether it is set for an empty home.
    private func selects(
        attributes: DashboardEntityAttributes,
        features: Int,
        isDisabled: Bool,
        call: @escaping (Service, [String: HADashboardValue]) -> Void
    ) -> [HAMoreInfoSelect] {
        let presenter = context.presenter
        var selects: [HAMoreInfoSelect] = []
        let modes = attributes.strings("operation_list")
        if WaterHeaterFeature.operationMode.isSupported(by: features), !modes.isEmpty {
            selects.append(HAMoreInfoSelect(
                id: "operation_mode",
                label: context.strings.mode,
                icon: .waterBoilerIcon,
                options: WaterHeaterOperationMode.sorted(modes).map {
                    HAControlSelectOption(id: $0, label: presenter.stateName($0, of: entity))
                },
                selection: Binding(
                    get: { entity.state },
                    set: { mode in
                        if let mode, mode != entity.state {
                            call(.setOperationMode, ["operation_mode": .string(mode)])
                        }
                    }
                ),
                isDisabled: isDisabled
            ))
        }
        if WaterHeaterFeature.awayMode.isSupported(by: features) {
            let current = attributes.string("away_mode").flatMap(WaterHeaterAwayMode.init(rawValue:))
            selects.append(HAMoreInfoSelect(
                id: "away_mode",
                label: presenter.attributeName("away_mode", of: entity),
                icon: (current ?? .off).icon,
                options: WaterHeaterAwayMode.allCases.map {
                    HAControlSelectOption(
                        id: $0.rawValue,
                        label: presenter.attributeText("away_mode", of: entity, value: $0.rawValue),
                        icon: $0.icon
                    )
                },
                selection: Binding(
                    get: { current?.rawValue },
                    set: { mode in
                        if let mode = mode.flatMap(WaterHeaterAwayMode.init(rawValue:)), mode != current {
                            call(.setAwayMode, ["away_mode": .bool(mode == .on)])
                        }
                    }
                ),
                isDisabled: isDisabled
            ))
        }
        return selects
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("climate.living_room") {
        DashboardMoreInfoWaterHeaterView(entity: entity)
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
