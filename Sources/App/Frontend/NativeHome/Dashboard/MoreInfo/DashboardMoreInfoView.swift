import HAKit
import SFSafeSymbols
import Shared
import SwiftUI

/// An entity's details, drawn natively: the controls of the entity's domain under a navigation
/// bar of the system's. The app's side of the frontend's more-info dialog, whose own header it
/// does not copy: a sheet of the app looks like the app's other sheets.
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

    /// The domains whose details are a row or a button, which half a screen holds.
    private static let compactDomains: Set<String> = [
        "scene", "script", "button", "input_button", "number", "input_number",
    ]

    /// How tall the sheet of an entity's details can be: a dial or a tall slider takes the screen,
    /// a single row starts at half of it.
    static func detents(forEntityId entityId: String) -> Set<PresentationDetent> {
        compactDomains.contains(DashboardEntityState.domain(of: entityId)) ? [.medium, .large] : [.large]
    }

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
        // Area, then device, as the frontend's dialog has over the name. An entity named after its
        // device is not said twice.
        let breadcrumb = [entityContext.area?.name, entityContext.device?.displayName].compactMap { $0 }
            .filter { !$0.isEmpty && $0 != title }
        NavigationStack {
            ScrollView {
                details
                    .padding(DesignSystem.Spaces.three)
                    .frame(maxWidth: .infinity)
            }
            .background(Color.haCardBackground.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .modifier(Subtitle(text: breadcrumb.joined(separator: DashboardEntityPresenter.separator)))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton(alternativeAction: onClose)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onOpenFrontendDialog) {
                        Image(systemSymbol: .chartXyaxisLine)
                    }
                    .accessibilityLabel(L10n.NativeHome.MoreInfo.historyAndSettings)
                }
            }
        }
    }

    @ViewBuilder
    private var details: some View {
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

    /// Area and device under the name, where the system's bar has a place for them.
    private struct Subtitle: ViewModifier {
        let text: String

        func body(content: Content) -> some View {
            if #available(iOS 26.0, *), !text.isEmpty {
                content.navigationSubtitle(text)
            } else {
                content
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
