import HAKit
import SFSafeSymbols
import SwiftUI

/// An entity's details, drawn natively: the controls of the entity's domain under a navigation
/// bar of the system's. The app's side of the frontend's more-info dialog, whose own header it
/// does not copy: a sheet of the app looks like the app's other sheets.
///
/// A domain with controls gets them; any other gets its state over its history. What the
/// frontend's dialog has beyond that (the logbook, the entity's settings) stays the frontend's:
/// `onOpenFrontendDialog` hands over to it.
public struct DashboardMoreInfoView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable

    private let onClose: () -> Void
    private let onOpenFrontendDialog: () -> Void

    public init(
        entity: DashboardEntityObservable,
        onClose: @escaping () -> Void,
        onOpenFrontendDialog: @escaping () -> Void
    ) {
        self.entity = entity
        self.onClose = onClose
        self.onOpenFrontendDialog = onOpenFrontendDialog
    }

    /// How tall the sheet of an entity's details can be: a dial or a tall slider takes the screen,
    /// a single row starts at half of it.
    public static func detents(forEntityId entityId: String) -> Set<PresentationDetent> {
        Domain(entityId: entityId)?.hasCompactDetails == true ? [.medium, .large] : [.large]
    }

    /// Whether an entity's details can be shown natively, as it is now.
    public static func isNative(_ entity: HAEntity?) -> Bool {
        guard let entity, Domain(rawValue: entity.domain)?.hasFrontendOnlyDetails != true else {
            return false
        }
        // A lock that asks for a code is worked from the frontend's dialog, which has the keypad.
        if entity.domain == Domain.lock.rawValue {
            return DashboardEntityAttributes(entity).string("code_format")?.isEmpty != false
        }
        return true
    }

    public var body: some View {
        let entityContext = context.hass.context(of: entity.entityId)
        let title = context.presenter.name(entityId: entity.entityId, entity: entity.entity)
        // Area, then device, as the frontend's dialog has over the name. An entity named after its
        // device is not said twice.
        let breadcrumb = [entityContext.area?.name, entityContext.device?.displayName].compactMap { $0 }
            .filter { !$0.isEmpty && $0 != title }
        NavigationStack {
            GeometryReader { proxy in
                ScrollView {
                    details
                        .padding(DesignSystem.Spaces.three)
                        // At least as tall as the sheet, so that controls sit in the middle of
                        // it and what is pinned to the bottom is at the bottom, as in the
                        // frontend's dialog. Taller content scrolls.
                        .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .top)
                }
            }
            .background(Color.haCardBackground.ignoresSafeArea())
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.inline)
            .modifier(Subtitle(text: breadcrumb.joined(separator: DashboardEntityPresenter.separator)))
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton(alternativeAction: onClose)
                        .tint(.primary)
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button(action: onOpenFrontendDialog) {
                        Image(systemSymbol: .chartXyaxisLine)
                    }
                    .tint(.primary)
                    .accessibilityLabel(context.strings.historyAndSettings)
                }
            }
        }
    }

    @ViewBuilder
    private var details: some View {
        if let state = entity.entity {
            // The time since the last change is words ("5 minutes ago") everywhere but on a
            // media player, whose position moves by the second.
            TimelineView(.periodic(from: .now, by: state.domain == Domain.mediaPlayer.rawValue ? 1 : 30)) { timeline in
                switch Domain(rawValue: state.domain) {
                case .light:
                    DashboardMoreInfoLightView(entity: state, now: timeline.date)
                case .cover:
                    DashboardMoreInfoCoverView(entity: state, now: timeline.date)
                case .climate:
                    DashboardMoreInfoClimateView(entity: state, now: timeline.date)
                case .lock:
                    DashboardMoreInfoLockView(entity: state, now: timeline.date, onNeedsCode: onOpenFrontendDialog)
                case .fan:
                    DashboardMoreInfoFanView(entity: state, now: timeline.date)
                case .mediaPlayer:
                    DashboardMoreInfoMediaPlayerView(entity: state, now: timeline.date)
                case .scene, .script, .button, .inputButton:
                    DashboardMoreInfoSceneView(entity: state, now: timeline.date)
                case .number, .inputNumber:
                    DashboardMoreInfoNumberView(entity: state, now: timeline.date)
                case .humidifier:
                    DashboardMoreInfoHumidifierView(entity: state, now: timeline.date)
                case .waterHeater:
                    DashboardMoreInfoWaterHeaterView(entity: state)
                case .vacuum:
                    DashboardMoreInfoVacuumView(entity: state, now: timeline.date)
                case .update:
                    DashboardMoreInfoUpdateView(entity: state, now: timeline.date)
                case .alarmControlPanel:
                    DashboardMoreInfoAlarmView(entity: state, now: timeline.date)
                case let domain? where domain.detailsAreASwitch:
                    DashboardMoreInfoToggleView(entity: state, now: timeline.date)
                default:
                    DashboardMoreInfoHistoryView(entity: state, now: timeline.date, onShowMore: onOpenFrontendDialog)
                }
            }
        } else {
            HAEmptyStateView(icon: .alertCircleOutlineIcon, heading: context.strings.entityNotFound)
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
