import HAKit
import SFSafeSymbols
import SwiftUI

/// An entity's details, drawn natively: the controls of the entity's domain under a navigation
/// bar of the system's. The app's side of the frontend's more-info dialog, whose own header it
/// does not copy: a sheet of the app looks like the app's other sheets.
///
/// A domain with controls gets them; any other gets its row over its history and activity. The
/// buttons of the frontend's dialog header are in the bar, each opening a screen of the sheet:
/// the entity's history, its settings, what it is related to and everything the server says of
/// it. What has no native version yet (adding the entity to something, a lock's keypad, the
/// media browser) is asked of whoever shows the dashboard by name, as a
/// ``DashboardUnavailableFeature``, to be said rather than swapped for something else.
public struct DashboardMoreInfoView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var entity: DashboardEntityObservable
    @State private var path: [DashboardMoreInfoRoute] = []

    private let onClose: () -> Void

    public init(entity: DashboardEntityObservable, onClose: @escaping () -> Void) {
        self.entity = entity
        self.onClose = onClose
    }

    private static let topMargin: CGFloat = 21
    private static let bottomMargin: CGFloat = 34

    /// How tall the sheet of an entity's details can be: the screen, as the frontend's dialog is
    /// on a phone whatever it holds.
    public static func detents(forEntityId _: String) -> Set<PresentationDetent> {
        [.large]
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
        NavigationStack(path: $path) {
            GeometryReader { proxy in
                ScrollView {
                    details
                        .padding(.horizontal, DesignSystem.Spaces.three)
                        // Where the frontend's dialog starts and ends its content, measured
                        // against it under the system's navigation bar and over the home indicator.
                        .padding(.top, Self.topMargin)
                        .padding(.bottom, Self.bottomMargin)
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
                // What the frontend's dialog has in its header: the entity's history, and for
                // an administrator its settings and a menu of the rest.
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if let state = entity.entity, EntityHistoryRules.hasOwnScreen(for: state) {
                        Button {
                            path.append(.history)
                        } label: {
                            Image(systemSymbol: .chartXyaxisLine)
                        }
                        .accessibilityLabel(context.strings.history)
                    }
                    if context.hass.user?.isAdmin == true, entity.entity != nil {
                        Button {
                            path.append(.settings)
                        } label: {
                            Image(systemSymbol: .gearshape)
                        }
                        .accessibilityLabel(context.strings.moreInfoSettings)
                    }
                    if let state = entity.entity {
                        DashboardMoreInfoMenu(entity: state) { path.append($0) }
                    }
                }
            }
            .tint(.primary)
            .navigationDestination(for: DashboardMoreInfoRoute.self) { route in
                switch route {
                case .history:
                    if let state = entity.entity {
                        DashboardMoreInfoHistoryScreen(entity: state)
                    }
                case .settings:
                    DashboardMoreInfoSettingsScreen(entityId: entity.entityId)
                case .related:
                    DashboardMoreInfoRelatedScreen(entityId: entity.entityId)
                case .details:
                    if let state = entity.entity {
                        DashboardMoreInfoDetailsScreen(entity: state)
                    }
                case .addTo:
                    DashboardMoreInfoAddToScreen(entityId: entity.entityId)
                case .vacuumCleanAreas:
                    DashboardMoreInfoVacuumCleanAreasScreen(entityId: entity.entityId)
                }
            }
            .environment(\.dashboardOpenMoreInfoRoute) { path.append($0) }
            // On a screen behind one of the bar's buttons (history, settings, details…) a drag
            // is for the screen: it scrolls, or goes back. Only the details themselves are
            // pulled down to close.
            .interactiveDismissDisabled(!path.isEmpty)
        }
    }

    @ViewBuilder
    private var details: some View {
        if let state = entity.entity {
            // The time since the last change is words ("5 minutes ago") everywhere but on a
            // media player and a timer, which move by the second.
            let ticksBySecond = [Domain.mediaPlayer.rawValue, Domain.timer.rawValue].contains(state.domain)
            TimelineView(.periodic(from: .now, by: ticksBySecond ? 1 : 30)) { timeline in
                if EntityHistoryRules.showsHistory(for: state) {
                    // A row of the entity's own, then what it read and did: `ha-more-info-info`.
                    VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                        controls(for: state, now: timeline.date)
                        DashboardMoreInfoHistorySections(entity: state, now: timeline.date)
                    }
                } else {
                    controls(for: state, now: timeline.date)
                }
            }
        } else {
            HAEmptyStateView(icon: .alertCircleOutlineIcon, heading: context.strings.entityNotFound)
        }
    }

    /// The part of the details that is the domain's own: its controls, or its row.
    @ViewBuilder
    private func controls(for state: HAEntity, now: Date) -> some View {
        switch Domain(rawValue: state.domain) {
        case .light:
            DashboardMoreInfoLightView(entity: state, now: now)
        case .cover:
            DashboardMoreInfoCoverView(entity: state, now: now)
        case .climate:
            DashboardMoreInfoClimateView(entity: state, now: now)
        case .lock:
            DashboardMoreInfoLockView(entity: state, now: now)
        case .fan:
            DashboardMoreInfoFanView(entity: state, now: now)
        case .mediaPlayer:
            DashboardMoreInfoMediaPlayerView(entity: state, now: now)
        case .scene, .button, .inputButton:
            DashboardMoreInfoSceneView(entity: state, now: now)
        case .script:
            DashboardMoreInfoScriptView(entity: state, now: now)
        case .automation:
            DashboardMoreInfoAutomationView(entity: state, now: now)
        case .counter:
            DashboardMoreInfoCounterView(entity: state, now: now)
        case .sun:
            DashboardMoreInfoSunView(entity: state, now: now)
        case .remote:
            DashboardMoreInfoRemoteView(entity: state, now: now)
        case .timer:
            DashboardMoreInfoTimerView(entity: state, now: now)
        case .group:
            DashboardMoreInfoGroupView(entity: state, now: now) { member in
                // The members' kind's own details, which never is a group again.
                AnyView(controls(for: member, now: now))
            }
        case .number, .inputNumber:
            DashboardMoreInfoNumberView(entity: state, now: now)
        case .select, .inputSelect:
            DashboardMoreInfoSelectView(entity: state)
        case .text, .inputText:
            DashboardMoreInfoTextView(entity: state)
        case .date, .time, .dateTime, .inputDatetime:
            DashboardMoreInfoDateTimeView(entity: state, now: now)
        case .humidifier:
            DashboardMoreInfoHumidifierView(entity: state, now: now)
        case .waterHeater:
            DashboardMoreInfoWaterHeaterView(entity: state)
        case .valve:
            DashboardMoreInfoValveView(entity: state, now: now)
        case .lawnMower:
            DashboardMoreInfoLawnMowerView(entity: state, now: now)
        case .vacuum:
            DashboardMoreInfoVacuumView(entity: state, now: now)
        case .update:
            DashboardMoreInfoUpdateView(entity: state, now: now)
        case .alarmControlPanel:
            DashboardMoreInfoAlarmView(entity: state, now: now)
        case .weather:
            DashboardMoreInfoWeatherView(entity: state, now: now)
        case .person:
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                DashboardMoreInfoStateView(entity: state, now: now)
                DashboardMoreInfoPersonView(entity: state)
            }
        case let domain? where domain.detailsAreASwitch:
            DashboardMoreInfoToggleView(entity: state, now: now)
        default:
            DashboardMoreInfoStateView(entity: state, now: now)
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
        onClose: {}
    )
    .environmentObject(DashboardPreviewFixtures.context)
}
