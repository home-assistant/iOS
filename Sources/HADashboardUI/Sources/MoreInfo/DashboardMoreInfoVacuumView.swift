import HAKit
import SwiftUI

/// The details of a robot vacuum: what it is doing, and the commands it takes. The app's side of
/// the frontend's `more-info-vacuum`.
struct DashboardMoreInfoVacuumView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardOpenMoreInfoRoute) private var openRoute

    let entity: HAEntity
    let now: Date

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let rules = VacuumRules(state: entity.state, features: attributes.supportedFeatures)
        let isUnavailable = rules.isUnavailable
        let speeds = attributes.strings("fan_speed_list")
        let call: (Service, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: .vacuum, service: service, entityId: entity.entityId, data: data)
        }
        var commands: [HAMoreInfoCommand] = []
        if rules.hasStartPause {
            let service = rules.startPauseService
            commands.append(HAMoreInfoCommand(
                id: Service.start.rawValue,
                icon: rules.usesLegacyStartPause ? .playPauseIcon : rules.showsPause ? .pauseIcon : .playIcon,
                label: rules.usesLegacyStartPause
                    ? context.strings.vacuumStartPause
                    : rules.showsPause ? context.strings.vacuumPause : context.strings.vacuumStart,
                isDisabled: rules.isStartPauseDisabled
            ) { call(service, [:]) })
        }
        if rules.supports(.stop) {
            commands.append(HAMoreInfoCommand(
                id: Service.stop.rawValue,
                icon: .stopIcon,
                label: context.strings.vacuumStop,
                isDisabled: !rules.canStop
            ) { call(.stop, [:]) })
        }
        if rules.supports(.returnHome) {
            commands.append(HAMoreInfoCommand(
                id: Service.returnToBase.rawValue,
                icon: .homeImportOutlineIcon,
                label: context.strings.vacuumReturnHome,
                isDisabled: !rules.canReturnHome
            ) { call(.returnToBase, [:]) })
        }
        if rules.supports(.locate) {
            commands.append(HAMoreInfoCommand(
                id: Service.locate.rawValue,
                icon: .mapMarkerIcon,
                label: context.strings.vacuumLocate,
                isDisabled: isUnavailable
            ) { call(.locate, [:]) })
        }
        if rules.supports(.cleanSpot) {
            commands.append(HAMoreInfoCommand(
                id: Service.cleanSpot.rawValue,
                icon: .targetVariantIcon,
                label: context.strings.vacuumCleanSpot,
                isDisabled: isUnavailable
            ) { call(.cleanSpot, [:]) })
        }
        let battery = DeviceBattery.ofDevice(
            ofEntity: entity.entityId,
            registry: context.hass.entities,
            state: context.states.entity
        )
        // A vacuum that reports a status says it in place of its state.
        let status = rules.supports(.status) && attributes.string("status") != nil
            ? context.presenter.attributeText("status", of: entity)
            : nil
        return HAMoreInfoVacuum(
            state: status ?? context.presenter.stateText(entity),
            lastChanged: entity.lastChanged,
            now: now,
            visualState: {
                switch VacuumState(state: entity.state) {
                case .cleaning, .on: .active
                case .returning: .returning
                case .paused: .paused
                case .docked: .docked
                case .error: .error
                case .idle, .off, .unavailable, .unknown: .idle
                }
            }(),
            color: context.presenter.color(entity: entity),
            battery: battery.map { HAMoreInfoBattery(level: $0.level, isCharging: $0.isCharging, isLow: $0.isLow) },
            commands: commands,
            selects: rules.supports(.fanSpeed) && !speeds.isEmpty ? [
                HAMoreInfoSelect(
                    id: "fan_speed",
                    label: context.presenter.attributeName("fan_speed", of: entity),
                    icon: .fanIcon,
                    options: speeds.map {
                        HAControlSelectOption(
                            id: $0,
                            label: context.presenter.attributeText("fan_speed", of: entity, value: $0)
                        )
                    },
                    selection: Binding(
                        get: { attributes.string("fan_speed") },
                        set: { speed in
                            if let speed, speed != attributes.string("fan_speed") {
                                call(.setFanSpeed, ["fan_speed": .string(speed)])
                            }
                        }
                    ),
                    isDisabled: isUnavailable
                ),
            ] : [],
            isUnavailable: isUnavailable,
            onCleanAreas: rules.supports(.cleanArea) ? { openRoute?(.vacuumCleanAreas) } : nil
        )
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("vacuum.downstairs", "docked", [
        "friendly_name": "Downstairs",
        "battery_level": 84,
        "supported_features": 8192 + 4 + 8 + 16 + 512,
    ]) {
        DashboardMoreInfoVacuumView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
