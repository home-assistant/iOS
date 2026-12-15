import HAKit
import Shared
import SwiftUI

/// An entity's details, drawn natively: the dialog's chrome around the controls of the entity's
/// domain. The app's side of the frontend's more-info dialog.
///
/// Only the domains in `nativeDomains` have controls here. What the frontend's dialog has beyond
/// them (history, logbook, the entity's settings) stays the frontend's: `onOpenFrontendDialog`
/// hands over to it.
struct DashboardMoreInfoView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let onClose: () -> Void
    private let onOpenFrontendDialog: () -> Void

    init(
        entity: DashboardEntityObservable,
        onClose: @escaping () -> Void,
        onOpenFrontendDialog: @escaping () -> Void
    ) {
        self.entity = entity
        self.onClose = onClose
        self.onOpenFrontendDialog = onOpenFrontendDialog
    }

    /// The domains whose details are drawn natively. Any other opens the frontend's dialog.
    static let nativeDomains: Set<String> = [
        "light", "switch", "input_boolean", "siren", "cover", "climate", "lock", "fan", "media_player",
        "scene", "script", "button", "input_button", "number", "input_number",
    ]

    /// Whether an entity's details can be shown natively, as it is now.
    static func isNative(_ entity: HAEntity?) -> Bool {
        guard let entity, nativeDomains.contains(entity.domain) else {
            return false
        }
        // A lock that asks for a code needs the frontend's keypad.
        if entity.domain == "lock", DashboardEntityAttributes(entity).string("code_format")?.isEmpty == false {
            return false
        }
        return true
    }

    var body: some View {
        let entityContext = context.hass.context(of: entity.entityId)
        let title = context.presenter.name(entityId: entity.entityId, entity: entity.entity)
        HAMoreInfoDialog(
            title: title,
            // An entity named after its device is not said twice.
            breadcrumb: [entityContext.area?.name, entityContext.device?.displayName].compactMap { $0 }
                .filter { !$0.isEmpty && $0 != title },
            onClose: onClose
        ) {
            Button(action: onOpenFrontendDialog) {
                MaterialDesignIconsImage(icon: .chartBoxOutlineIcon, size: 24)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(L10n.NativeHome.MoreInfo.historyAndSettings)
        } content: {
            if let state = entity.entity {
                // The time since the last change is words ("5 minutes ago") everywhere but on a
                // media player, whose position moves by the second.
                TimelineView(.periodic(from: .now, by: state.domain == "media_player" ? 1 : 30)) { timeline in
                    switch state.domain {
                    case "light":
                        DashboardMoreInfoLightView(entity: state, now: timeline.date)
                    case "cover":
                        DashboardMoreInfoCoverView(entity: state, now: timeline.date)
                    case "climate":
                        DashboardMoreInfoClimateView(entity: state, now: timeline.date)
                    case "lock":
                        DashboardMoreInfoLockView(entity: state, now: timeline.date, onNeedsCode: onOpenFrontendDialog)
                    case "fan":
                        DashboardMoreInfoFanView(entity: state, now: timeline.date)
                    case "media_player":
                        DashboardMoreInfoMediaPlayerView(entity: state, now: timeline.date)
                    case "scene", "script", "button", "input_button":
                        DashboardMoreInfoSceneView(entity: state, now: timeline.date)
                    case "number", "input_number":
                        DashboardMoreInfoNumberView(entity: state, now: timeline.date)
                    default:
                        DashboardMoreInfoToggleView(entity: state, now: timeline.date)
                    }
                }
            } else {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, heading: L10n.NativeHome.entityNotFound)
            }
        }
    }
}

#Preview {
    DashboardMoreInfoView(
        entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling"),
        onClose: {},
        onOpenFrontendDialog: {}
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
