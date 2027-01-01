import HAKit
import SFSafeSymbols
import SwiftUI

/// One entity's details under the system's navigation bar: its name, area and device in the bar,
/// the buttons of the frontend's dialog header (history, settings, the menu), and the controls of
/// its domain under them. The first screen of ``DashboardMoreInfoView``, and the screen pushed
/// onto it for a related entity.
struct DashboardMoreInfoScreen: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardMoreInfoPush) private var push
    @ObservedObject private var entity: DashboardEntityObservable
    /// The registry entry of an entity that keeps favourites, which has the ones it saves.
    @State private var settings: HADashboardValue?
    @State private var isConfirmingReset = false
    @State private var failure: String?

    init(entity: DashboardEntityObservable) {
        self.entity = entity
    }

    private static var topMargin: CGFloat { 21 }
    private static var bottomMargin: CGFloat { 34 }

    var body: some View {
        let entityContext = context.hass.context(of: entity.entityId)
        let title = context.presenter.name(entityId: entity.entityId, entity: entity.entity)
        // Area, then device, as the frontend's dialog has over the name. An entity named after its
        // device is not said twice.
        let breadcrumb = [entityContext.area?.name, entityContext.device?.displayName].compactMap { $0 }
            .filter { !$0.isEmpty && $0 != title }
        let open: (DashboardMoreInfoRoute) -> Void = { route in
            push?(DashboardMoreInfoDestination(entityId: entity.entityId, route: route))
        }
        GeometryReader { proxy in
            // A camera's picture is as wide as the sheet and right under its bar:
            // `[data-domain="camera"] .content { padding: 0 }`.
            let isCamera = entity.entity?.domain == Domain.camera.rawValue
            ScrollView {
                details
                    .padding(.horizontal, isCamera ? .zero : DesignSystem.Spaces.three)
                    // Where the frontend's dialog starts and ends its content, measured
                    // against it under the system's navigation bar and over the home indicator.
                    .padding(.top, isCamera ? .zero : Self.topMargin)
                    .padding(.bottom, isCamera ? .zero : Self.bottomMargin)
                    // At least as tall as the sheet, so that controls sit in the middle of
                    // it and what is pinned to the bottom is at the bottom, as in the
                    // frontend's dialog. Taller content scrolls.
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height, alignment: .top)
            }
        }
        .haThemedText()
        .haDialogSurface()
        .haThemedNavigationTitle()
        .navigationTitle(title)
        .navigationBarTitleDisplayMode(.inline)
        .modifier(Subtitle(text: breadcrumb.joined(separator: DashboardEntityPresenter.separator)))
        .toolbar {
            // What the frontend's dialog has in its header: the entity's history, and for
            // an administrator its settings and a menu of the rest.
            ToolbarItemGroup(placement: .topBarTrailing) {
                if let state = entity.entity, EntityHistoryRules.hasOwnScreen(for: state) {
                    Button {
                        open(.history)
                    } label: {
                        Image(systemSymbol: .chartXyaxisLine)
                    }
                    .accessibilityLabel(context.strings.history)
                }
                if context.hass.user?.isAdmin == true, entity.entity != nil {
                    Button {
                        open(.settings)
                    } label: {
                        Image(systemSymbol: .gearshape)
                    }
                    .accessibilityLabel(context.strings.moreInfoSettings)
                }
                if let state = entity.entity {
                    DashboardMoreInfoMenu(
                        entity: state,
                        canResetFavorites: Domain(entityId: state.entityId).map {
                            EntityFavorites.hasCustomFavorites(entry: settings, domain: $0)
                        } ?? false,
                        onResetFavorites: { isConfirmingReset = true },
                        onOpen: open
                    )
                }
            }
        }
        .tint(.primary)
        .environment(\.dashboardOpenMoreInfoRoute, open)
        // Read again when a screen that edits the favourites is left.
        .task(id: entity.entityId) {
            await loadFavorites()
        }
        .alert(
            domain == .light ? context.strings.favoritesResetColors : context.strings.moreInfoResetFavorites,
            isPresented: $isConfirmingReset
        ) {
            Button(context.strings.cancel, role: .cancel) {}
            Button(context.strings.favoritesReset, role: .destructive) {
                resetFavorites()
            }
        } message: {
            Text(context.strings.favoritesResetText(domain))
        }
        .alert(
            context.strings.settingsFailed,
            isPresented: Binding(get: { failure != nil }, set: { if !$0 { failure = nil } }),
            presenting: failure
        ) { _ in
            Button(context.strings.ok, role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    // MARK: - Favourites

    private var domain: Domain {
        Domain(entityId: entity.entityId) ?? .light
    }

    private func loadFavorites() async {
        guard let state = entity.entity, DashboardMoreInfoMenu.hasFavorites(state),
              context.hass.entities[state.entityId] != nil else {
            return
        }
        settings = await context.loadEntitySettings(state.entityId) ?? settings
    }

    private func resetFavorites() {
        context.feedback(.tap)
        Task {
            failure = await context.saveEntitySettings(
                entity.entityId,
                EntityFavorites.resetChanges(domain: domain)
            )
            await loadFavorites()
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

    /// The registry entry read for this entity, not for a group's stand-in for its members.
    private func settings(of state: HAEntity) -> HADashboardValue? {
        state.entityId == entity.entityId ? settings : nil
    }

    /// The part of the details that is the domain's own: its controls, or its row.
    @ViewBuilder
    private func controls(for state: HAEntity, now: Date) -> some View {
        switch Domain(rawValue: state.domain) {
        case .light:
            DashboardMoreInfoLightView(entity: state, settings: settings(of: state), now: now)
        case .cover:
            DashboardMoreInfoCoverView(entity: state, settings: settings(of: state), now: now)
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
            DashboardMoreInfoValveView(entity: state, settings: settings(of: state), now: now)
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
        case .camera:
            DashboardMoreInfoCameraView(entity: state)
        case .image:
            DashboardMoreInfoImageView(entity: state, now: now)
        case .calendar:
            DashboardMoreInfoCalendarView(entity: state, now: now)
        case .conversation:
            DashboardMoreInfoConversationView(entity: state, now: now)
        case .siren:
            DashboardMoreInfoSirenView(entity: state, now: now)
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
    NavigationStack {
        DashboardMoreInfoScreen(entity: DashboardPreviewFixtures.context.states.observable(for: "light.ceiling"))
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
