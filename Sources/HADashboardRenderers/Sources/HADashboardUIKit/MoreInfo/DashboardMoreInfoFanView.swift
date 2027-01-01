import HAKit
import SwiftUI

/// The details of a fan: its speed, or a switch for a fan that only turns on and off. The app's
/// side of the frontend's `more-info-fan`.
struct DashboardMoreInfoFanView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var control = DashboardControlValue()

    let entity: HAEntity
    let now: Date

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let features = attributes.supportedFeatures
        let isOn = entity.state == Domain.State.on.rawValue
        // A fan that is not running reads as zero whatever speed it remembers.
        let isActive = EntityStateActivity.isActive(entityId: entity.entityId, state: entity.state)
        let percentage = isActive ? attributes.number("percentage") ?? 0 : 0
        let step = attributes.number("percentage_step")
        let setPercentage: (Double) -> Void = { value in
            context.callService(
                domain: .fan,
                service: .setPercentage,
                entityId: entity.entityId,
                data: ["percentage": .number(value)]
            )
        }
        let canSwitch = FanFeature.turnOn.isSupported(by: features) || FanFeature.turnOff.isSupported(by: features)
        let speed: HAMoreInfoFan.Speed = if !FanFeature.setSpeed.isSupported(by: features) {
            .toggle
        } else if FanSpeeds.showsButtons(step: step) {
            // Fastest at the top, as the frontend reverses them.
            .steps(
                FanSpeeds.options(step: step, entity: entity, context: context).reversed(),
                selection: Binding(
                    get: { FanSpeeds.speed(forPercentage: percentage, step: step).id },
                    set: { selected in
                        if let speed = selected.flatMap(FanSpeed.init(id:)) {
                            setPercentage(FanSpeeds.percentage(for: speed, step: step))
                        }
                    }
                )
            )
        } else {
            .percentage(
                Binding(get: { control.value }, set: { control.set($0, commit: setPercentage) }),
                step: max(step ?? 1, 1),
                powerLabel: canSwitch
                    ? (
                        isOn ? HADesignSystemEnvironment.current.strings.turnOff
                            : HADesignSystemEnvironment.current.strings.turnOn
                    )
                    : nil
            )
        }
        HAMoreInfoFan(
            state: context.presenter.text(
                nil,
                defaultParts: DashboardEntityPresenter.defaultStateParts(forDomain: Domain.fan.rawValue),
                entityId: entity.entityId,
                entity: entity
            ) ?? context.presenter.stateText(entity),
            lastChanged: entity.lastChanged,
            now: now,
            isOn: Binding(
                get: { isOn },
                set: { context.callService(
                    domain: .fan,
                    service: $0 ? .turnOn : .turnOff,
                    entityId: entity.entityId
                ) }
            ),
            speed: speed,
            color: context.presenter.color(entity: entity),
            isUnavailable: entity.state == Domain.State.unavailable.rawValue,
            selects: selects(attributes: attributes, features: features)
        )
        .onAppear { control.sync(percentage) }
        .onChange(of: percentage) { control.sync($0) }
    }

    /// The pickers under the speed: preset, direction and oscillation, as far as the fan has them.
    private func selects(attributes: DashboardEntityAttributes, features: Int) -> [HAMoreInfoSelect] {
        let presenter = context.presenter
        let isDisabled = entity.state == Domain.State.unavailable.rawValue
        var selects: [HAMoreInfoSelect] = []
        let presets = attributes.strings("preset_modes")
        if FanFeature.presetMode.isSupported(by: features), !presets.isEmpty {
            selects.append(HAMoreInfoSelect(
                id: "preset_mode",
                label: presenter.attributeName("preset_mode", of: entity),
                icon: .tuneVariantIcon,
                options: presets.map {
                    HAControlSelectOption(id: $0, label: presenter.attributeText("preset_mode", of: entity, value: $0))
                },
                selection: Binding(
                    get: { attributes.string("preset_mode") },
                    set: { mode in
                        if let mode {
                            context.callService(
                                domain: .fan,
                                service: .setPresetMode,
                                entityId: entity.entityId,
                                data: ["preset_mode": .string(mode)]
                            )
                        }
                    }
                ),
                isDisabled: isDisabled
            ))
        }
        if FanFeature.direction.isSupported(by: features) {
            let current = attributes.string("direction").flatMap(FanDirection.init(rawValue:))
            selects.append(HAMoreInfoSelect(
                id: "direction",
                label: presenter.attributeName("direction", of: entity),
                icon: current?.icon ?? FanDirection.forward.icon,
                options: FanDirection.allCases.map {
                    HAControlSelectOption(
                        id: $0.rawValue,
                        label: presenter.attributeText("direction", of: entity, value: $0.rawValue),
                        icon: $0.icon
                    )
                },
                selection: Binding(
                    get: { current?.rawValue },
                    set: { direction in
                        if let direction, direction != current?.rawValue {
                            context.callService(
                                domain: .fan,
                                service: .setDirection,
                                entityId: entity.entityId,
                                data: ["direction": .string(direction)]
                            )
                        }
                    }
                ),
                isDisabled: isDisabled
            ))
        }
        if FanFeature.oscillate.isSupported(by: features) {
            let isOscillating = attributes.bool("oscillating") == true
            selects.append(HAMoreInfoSelect(
                id: "oscillating",
                label: presenter.attributeName("oscillating", of: entity),
                icon: .arrowOscillatingOffIcon,
                options: [true, false].map { value in
                    HAControlSelectOption(
                        id: String(value),
                        label: presenter.attributeText("oscillating", of: entity, value: value),
                        icon: value ? .arrowOscillatingIcon : .arrowOscillatingOffIcon
                    )
                },
                selection: Binding(
                    get: { String(isOscillating) },
                    set: { selected in
                        if let value = selected.flatMap(Bool.init), value != isOscillating {
                            context.callService(
                                domain: .fan,
                                service: .oscillate,
                                entityId: entity.entityId,
                                data: ["oscillating": .bool(value)]
                            )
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
    if let entity = DashboardPreviewFixtures.context.states.entity("fan.ceiling") {
        DashboardMoreInfoFanView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
