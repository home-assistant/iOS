import HAKit
import Shared
import SwiftUI

/// The details of a robot vacuum: what it is doing, and the commands it takes. The app's side of
/// the frontend's `more-info-vacuum`.
struct DashboardMoreInfoVacuumView: View {
    @EnvironmentObject private var context: DashboardContext

    let entity: HAEntity
    let now: Date

    /// The bits of `VacuumEntityFeature` the dialog depends on.
    private enum Feature {
        static let pause = 4
        static let stop = 8
        static let returnHome = 16
        static let fanSpeed = 32
        static let locate = 512
        static let cleanSpot = 1024
        static let start = 8192
    }

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let isUnavailable = entity.state == "unavailable"
        let isCleaning = VacuumState(state: entity.state) == .cleaning
        let speeds = attributes.strings("fan_speed_list")
        let call: (Service, [String: HADashboardValue]) -> Void = { service, data in
            context.callService(domain: .vacuum, service: service, entityId: entity.entityId, data: data)
        }
        let command: (Int, Service, MaterialDesignIcons, String)
            -> HAMoreInfoCommand? = { feature, service, icon, label in
                attributes.supports(feature)
                    ?
                    HAMoreInfoCommand(id: service.rawValue, icon: icon, label: label, isDisabled: isUnavailable) {
                        call(
                            service,
                            [:]
                        )
                    }
                    : nil
            }
        HAMoreInfoVacuum(
            state: context.presenter.stateText(entity),
            lastChanged: entity.lastChanged,
            now: now,
            visualState: {
                switch VacuumState(state: entity.state) {
                case .cleaning: .active
                case .returning: .returning
                case .paused: .paused
                case .docked: .docked
                case .error: .error
                case .idle, .unknown: .idle
                }
            }(),
            color: context.presenter.color(entity: entity),
            battery: attributes.number("battery_level").map { HAMoreInfoBattery(level: $0, isLow: $0 < 20) },
            commands: [
                // One button starts and pauses, as in the frontend, when the vacuum can do both.
                isCleaning
                    ? command(Feature.pause, .pause, .pauseIcon, L10n.NativeHome.MoreInfo.Vacuum.pause)
                    : command(Feature.start, .start, .playIcon, L10n.NativeHome.MoreInfo.Vacuum.start),
                command(Feature.stop, .stop, .stopIcon, L10n.NativeHome.MoreInfo.Vacuum.stop),
                command(Feature.cleanSpot, .cleanSpot, .targetVariantIcon, L10n.NativeHome.MoreInfo.Vacuum.cleanSpot),
                command(Feature.locate, .locate, .mapMarkerIcon, L10n.NativeHome.MoreInfo.Vacuum.locate),
                command(
                    Feature.returnHome,
                    .returnToBase,
                    .homeMapMarkerIcon,
                    L10n.NativeHome.MoreInfo.Vacuum.returnHome
                ),
            ].compactMap { $0 },
            selects: attributes.supports(Feature.fanSpeed) && !speeds.isEmpty ? [
                HAMoreInfoSelect(
                    id: "fan_speed",
                    label: L10n.NativeHome.MoreInfo.fanMode,
                    icon: .fanIcon,
                    options: speeds.map {
                        HAControlSelectOption(id: $0, label: ClimateControlState.displayName(forMode: $0))
                    },
                    selection: Binding(
                        get: { attributes.string("fan_speed") },
                        set: { speed in
                            if let speed {
                                call(.setFanSpeed, ["fan_speed": .string(speed)])
                            }
                        }
                    ),
                    isDisabled: isUnavailable
                ),
            ] : [],
            isUnavailable: isUnavailable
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
