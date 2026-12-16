import HAKit
import Shared
import SwiftUI

/// The details of a cover: where it is, and its open, stop and close commands. The app's side of
/// the frontend's `more-info-cover`.
struct DashboardMoreInfoCoverView: View {
    @EnvironmentObject private var context: DashboardContext
    @StateObject private var position = DashboardControlValue()
    @StateObject private var tilt = DashboardControlValue()

    let entity: HAEntity
    let now: Date

    /// The bits of `CoverEntityFeature` the dialog depends on.
    private enum Feature {
        static let open = 1
        static let close = 2
        static let setPosition = 4
        static let stop = 8
        static let setTiltPosition = 128
    }

    var body: some View {
        let attributes = DashboardEntityAttributes(entity)
        let isUnavailable = entity.state == "unavailable"
        let currentPosition = attributes.number("current_position")
        let currentTilt = attributes.number("current_tilt_position")
        let call: (String) -> Void = { service in
            context.callService(domain: "cover", service: service, entityId: entity.entityId)
        }
        // What opens sideways has arrows that say so: the frontend's `computeOpenIcon`.
        let isHorizontal = ["awning", "door", "gate", "curtain"].contains(attributes.string("device_class"))
        let hasButtons = attributes.supports(Feature.open) || attributes.supports(Feature.close)
            || attributes.supports(Feature.stop)
        HAMoreInfoCover(
            state: context.presenter.text(
                nil,
                defaultParts: DashboardEntityPresenter.defaultStateParts(forDomain: "cover"),
                entityId: entity.entityId,
                entity: entity
            ) ?? context.presenter.stateText(entity),
            lastChanged: entity.lastChanged,
            now: now,
            color: context.presenter.color(entity: entity),
            position: attributes.supports(Feature.setPosition) && currentPosition != nil ? Binding(
                get: { position.value },
                set: { newValue in
                    position.set(newValue) { value in
                        context.callService(
                            domain: "cover",
                            service: "set_cover_position",
                            entityId: entity.entityId,
                            data: ["position": .number(value.rounded())]
                        )
                    }
                }
            ) : nil,
            tiltPosition: attributes.supports(Feature.setTiltPosition) && currentTilt != nil ? Binding(
                get: { tilt.value },
                set: { newValue in
                    tilt.set(newValue) { value in
                        context.callService(
                            domain: "cover",
                            service: "set_cover_tilt_position",
                            entityId: entity.entityId,
                            data: ["tilt_position": .number(value.rounded())]
                        )
                    }
                }
            ) : nil,
            buttons: hasButtons ? HAStateControlCoverButtons(
                open: attributes.supports(Feature.open) ? HAMoreInfoCommand(
                    id: "open",
                    icon: isHorizontal ? .arrowExpandHorizontalIcon : .arrowUpIcon,
                    label: L10n.NativeHome.Cover.open,
                    isDisabled: isUnavailable || currentPosition == 100 || entity.state == "opening"
                ) { call("open_cover") } : nil,
                stop: attributes.supports(Feature.stop) ? HAMoreInfoCommand(
                    id: "stop",
                    icon: .stopIcon,
                    label: L10n.NativeHome.Cover.stop,
                    isDisabled: isUnavailable
                ) { call("stop_cover") } : nil,
                close: attributes.supports(Feature.close) ? HAMoreInfoCommand(
                    id: "close",
                    icon: isHorizontal ? .arrowCollapseHorizontalIcon : .arrowDownIcon,
                    label: L10n.NativeHome.Cover.close,
                    isDisabled: isUnavailable || currentPosition == 0 || entity.state == "closing"
                ) { call("close_cover") } : nil
            ) : nil,
            isUnavailable: isUnavailable
        )
        .onAppear {
            position.sync(currentPosition ?? 0)
            tilt.sync(currentTilt ?? 0)
        }
        .onChange(of: currentPosition) { position.sync($0 ?? 0) }
        .onChange(of: currentTilt) { tilt.sync($0 ?? 0) }
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("cover.blinds") {
        DashboardMoreInfoCoverView(entity: entity, now: Date())
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
