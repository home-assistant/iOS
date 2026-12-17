import HAKit
import SwiftUI

/// The details of a lawn mower: what it is doing, and the commands it takes. The app's side of
/// the frontend's `more-info-lawn_mower`.
struct DashboardMoreInfoLawnMowerView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    var body: some View {
        let state = LawnMowerState(rawValue: entity.state)
        let features = DashboardEntityAttributes(entity).supportedFeatures
        let isUnavailable = state == .unavailable
        // One button starts and pauses, as in the frontend: it pauses while the mower mows and
        // can be paused, and starts it otherwise.
        let showsPause = state == .mowing && LawnMowerFeature.pause.isSupported(by: features)
        let call: (Service) -> Void = { service in
            context.callService(domain: .lawnMower, service: service, entityId: entity.entityId)
        }
        var commands: [HAMoreInfoCommand] = []
        if LawnMowerFeature.startMowing.isSupported(by: features) || LawnMowerFeature.pause.isSupported(by: features) {
            commands.append(
                showsPause
                    ? HAMoreInfoCommand(
                        id: Service.pause.rawValue,
                        icon: .pauseIcon,
                        label: context.strings.lawnMowerPause,
                        isDisabled: isUnavailable
                    ) { call(.pause) }
                    : HAMoreInfoCommand(
                        id: Service.startMowing.rawValue,
                        icon: .playIcon,
                        label: context.strings.lawnMowerStart,
                        isDisabled: isUnavailable || !LawnMowerFeature.startMowing.isSupported(by: features)
                            || state == .mowing
                    ) { call(.startMowing) }
            )
        }
        if LawnMowerFeature.stop.isSupported(by: features) {
            commands.append(HAMoreInfoCommand(
                id: Service.stop.rawValue,
                icon: .stopIcon,
                label: context.strings.lawnMowerStop,
                isDisabled: isUnavailable || state == .docked || state == .idle
            ) { call(.stop) })
        }
        if LawnMowerFeature.dock.isSupported(by: features) {
            commands.append(HAMoreInfoCommand(
                id: Service.dock.rawValue,
                icon: .homeImportOutlineIcon,
                label: context.strings.lawnMowerDock,
                isDisabled: isUnavailable || state == .docked
            ) { call(.dock) })
        }
        let battery = DeviceBattery.ofDevice(
            ofEntity: entity.entityId,
            registry: context.hass.entities,
            state: context.states.entity
        )
        return HAMoreInfoLawnMower(
            state: context.presenter.stateText(entity),
            lastChanged: entity.lastChanged,
            now: now,
            visualState: state?.visualState ?? .idle,
            color: context.presenter.color(entity: entity),
            battery: battery.map { HAMoreInfoBattery(level: $0.level, isCharging: $0.isCharging, isLow: $0.isLow) },
            commands: commands
        )
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.entity("lawn_mower.garden", "mowing", [
        "friendly_name": "Garden",
        "supported_features": 1 + 2 + 4,
    ]) {
        DashboardMoreInfoLawnMowerView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
