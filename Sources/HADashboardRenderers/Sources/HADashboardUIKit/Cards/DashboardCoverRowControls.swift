import HAKit
import SwiftUI

/// The buttons at the end of a cover's row: the frontend's `ha-cover-controls`, or its
/// `ha-cover-tilt-controls` for a cover that only tilts.
///
/// A button the cover has no use for keeps its place, so that the buttons of several rows line up.
struct DashboardCoverRowControls: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.haTextColors) private var textColors

    let entity: HAEntity

    var body: some View {
        let cover = CoverRules(state: entity.state, attributes: entity.attributes.dictionary)
        let mode = cover.defaultMode
        let isTilt = mode == .tilt
        let strings = context.strings
        HStack(spacing: 0) {
            button(
                .open,
                icon: isTilt ? .arrowTopRightIcon : DeviceClass.coverOpenIcon(cover.deviceClass),
                label: isTilt ? strings.coverOpenTiltLabel : strings.coverOpenLabel,
                isSupported: cover.supports(isTilt ? .openTilt : .open),
                cover: cover
            )
            button(
                .stop,
                icon: .stopIcon,
                label: strings.coverStopLabel,
                isSupported: cover.supports(isTilt ? .stopTilt : .stop),
                cover: cover
            )
            button(
                .close,
                icon: isTilt ? .arrowBottomLeftIcon : DeviceClass.coverCloseIcon(cover.deviceClass),
                label: isTilt ? strings.coverCloseTiltLabel : strings.coverCloseLabel,
                isSupported: cover.supports(isTilt ? .closeTilt : .close),
                cover: cover
            )
        }
        .padding(.trailing, -DesignSystem.Spaces.one)
    }

    private func button(
        _ action: CoverAction,
        icon: MaterialDesignIcons,
        label: String,
        isSupported: Bool,
        cover: CoverRules
    ) -> some View {
        HAIconButton(icon: icon, label: label, color: textColors.primary) {
            context.callService(
                domain: .cover,
                service: CoverRules.service(for: action, mode: cover.defaultMode),
                entityId: entity.entityId
            )
        }
        .disabled(!isSupported || !cover.canPerform(action, mode: cover.defaultMode))
        .opacity(isSupported ? 1 : 0)
        .accessibilityHidden(!isSupported)
    }
}

#Preview {
    if let entity = DashboardPreviewFixtures.context.states.entity("cover.blinds") {
        DashboardCoverRowControls(entity: entity)
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
