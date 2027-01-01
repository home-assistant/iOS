import HAKit
import SwiftUI

/// The details of a humidifier: its dial, what it reads, and its mode. The app's side of the
/// frontend's `more-info-humidifier`.
struct DashboardMoreInfoHumidifierView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var target = DashboardControlValue(delay: .seconds(1))

    let entity: HAEntity
    let now: Date

    /// `HumidifierEntityFeature.MODES`.
    private static let modesFeature = 1

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let isUnavailable = entity.state == "unavailable"
        let isOn = entity.state == "on"
        let humidity = attributes.number("humidity")
        let current = attributes.number("current_humidity")
        let modes = attributes.strings("available_modes")
        let call: (Service, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: .humidifier, service: service, entityId: entity.entityId, data: data)
        }
        HAMoreInfoHumidifier(
            readings: current.map {
                [HAMoreInfoReading(
                    label: context.strings.currentHumidity,
                    value: "\(context.presenter.format($0))%"
                )]
            } ?? [],
            target: humidity == nil ? nil : Binding(
                get: { target.value },
                set: { newValue in
                    target.set(newValue) { call(.setHumidity, ["humidity": .number($0.rounded())]) }
                }
            ),
            state: context.presenter.stateText(entity),
            scale: HACircularSliderScale(
                min: attributes.number("min_humidity") ?? 0,
                max: attributes.number("max_humidity") ?? 100,
                step: 1
            ),
            current: current,
            color: context.presenter.color(entity: entity),
            action: attributes.string("action").map(ClimateControlState.displayName(forMode:)),
            isActive: isOn,
            isUnavailable: isUnavailable,
            selects: [
                // The dial has no switch of its own: the humidifier is turned on and off here.
                HAMoreInfoSelect(
                    id: "state",
                    label: context.strings.humidifierState,
                    icon: .powerIcon,
                    options: [Domain.State.on, .off].map { state in
                        HAControlSelectOption(
                            id: state.rawValue,
                            label: context.presenter.stateName(state.rawValue, domain: Domain.humidifier.rawValue)
                                .leadingCapitalized
                        )
                    },
                    selection: Binding(
                        get: { entity.state },
                        set: { state in
                            if let state {
                                call(state == Domain.State.on.rawValue ? .turnOn : .turnOff, [:])
                            }
                        }
                    ),
                    isDisabled: isUnavailable
                ),
            ] + (attributes.supports(Self.modesFeature) && !modes.isEmpty ? [
                HAMoreInfoSelect(
                    id: "mode",
                    label: context.strings.mode,
                    icon: .tuneVariantIcon,
                    options: modes.map {
                        HAControlSelectOption(
                            id: $0,
                            label: context.presenter.attributeText("mode", of: entity, value: $0)
                        )
                    },
                    selection: Binding(
                        get: { attributes.string("mode") },
                        set: { mode in
                            if let mode {
                                call(.setMode, ["mode": .string(mode)])
                            }
                        }
                    ),
                    // Only while it is unavailable: a mode can be set while it is off.
                    isDisabled: isUnavailable
                ),
            ] : [])
        )
        .onAppear { target.sync(humidity ?? 0) }
        .onChange(of: humidity) { target.sync($0 ?? 0) }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("humidifier.bedroom", "on", [
        "friendly_name": "Bedroom humidifier",
        "humidity": 45,
        "current_humidity": 38,
        "min_humidity": 30,
        "max_humidity": 70,
    ]) {
        DashboardMoreInfoHumidifierView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
