import Shared
import SwiftUI

/// The signed-in app: the home, the user's dashboards and the settings as tabs, with an entity's
/// details over them.
struct TVHomeView: View {
    @Environment(\.scenePhase) private var scenePhase
    @ObservedObject var model: TVHomeModel
    @AppStorage(TVSettingsView.showsCustomCardsKey) private var showsCustomCards = false
    @AppStorage(TVAppearance.key) private var appearance = TVAppearance.auto
    @StateObject private var system = TVSystemAppearance()
    @State private var tab = Self.homeTab

    /// What the tabs of the home and the settings are told apart by from the dashboards', which are their
    /// addresses: those have no slash.
    private static let homeTab = "/home"
    private static let settingsTab = "/settings"
    private static let tabIconSize = CGSize(width: 40, height: 40)

    var body: some View {
        Group {
            switch model.status {
            case .loading:
                ProgressView(L10n.TvApp.Home.connecting(model.server.info.name))
            case .unreachable:
                TVUnreachableView(serverName: model.server.info.name)
            case .ready:
                tabs
            }
        }
        .tvNotices(for: model)
        .environmentObject(model.context)
        .environment(\.tvDashboardStrings, .app)
        .environment(\.tvShowsCustomCards, showsCustomCards)
        .preferredColorScheme(model.theme.isDark ? .dark : .light)
        .onAppear { system.follow() }
        .onChange(of: appearance.isDark(isSystemDark: system.isDark), initial: true) { _, isDark in
            model.isDark = isDark
        }
        .task {
            await model.start()
        }
        .onOpenURL { url in
            model.open(url)
        }
        .onChange(of: model.sidebarDashboards.map(\.id)) { before, after in
            // Another device removed the dashboard that is shown.
            if before.contains(tab), !after.contains(tab) {
                tab = Self.homeTab
            }
        }
        .onChange(of: model.linkedRoute) { _, route in
            if route != nil {
                tab = Self.homeTab
            }
        }
        .onChange(of: scenePhase) { _, phase in
            switch phase {
            case .active: Task { await model.resume() }
            case .background: model.pause()
            default: break
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { model.details != nil },
            set: {
                if !$0 {
                    model.details = nil
                }
            }
        )) {
            if let entity = model.details {
                details(of: entity)
                    .saturation(model.isCurrent ? 1 : 0)
                    .tvNotices(for: model)
                    .environmentObject(model.context)
                    .environment(\.tvDashboardStrings, .app)
            }
        }
        .fullScreenCover(isPresented: Binding(
            get: { model.asksForArea },
            // Going back is an answer too: it is asked once, and can be said in the settings.
            set: {
                if !$0, model.asksForArea {
                    model.chooseArea(nil)
                }
            }
        )) {
            TVAreaPickerView(groups: model.areaGroups, selection: nil) { model.chooseArea($0) }
        }
        .alert(
            model.alert?.title ?? "",
            isPresented: Binding(get: { model.alert != nil }, set: {
                if !$0 {
                    model.alert = nil
                }
            }),
            presenting: model.alert
        ) { alert in
            if case let .confirm(request, _) = alert {
                Button(L10n.yesLabel) {
                    model.context.confirm(request)
                }
                Button(L10n.cancelLabel, role: .cancel) {}
            } else {
                // The role is what lets the remote's Menu button close it.
                Button(L10n.okLabel, role: .cancel) {}
            }
        } message: { alert in
            if let message = alert.message {
                Text(message)
            }
        }
    }

    /// A camera plays; anything else shows what it is doing and what can be done to it.
    @ViewBuilder private func details(of entity: DashboardEntityObservable) -> some View {
        if DashboardEntityState.domain(of: entity.entityId) == Domain.camera.rawValue {
            TVCameraView(
                entity: entity,
                name: model.context.presenter.name(entityId: entity.entityId, entity: entity.entity),
                server: model.server,
                theme: model.theme
            )
        } else {
            TVEntityDetailsView(entity: entity, theme: model.theme)
        }
    }

    private var tabs: some View {
        TabView(selection: $tab) {
            Tab(L10n.TvApp.Tab.home, systemImage: "house.fill", value: Self.homeTab) {
                TVDashboardPage(model: model, root: .home(viewPath: NativeHomePath.overview))
            }
            ForEach(model.sidebarDashboards) { dashboard in
                Tab(value: dashboard.urlPath) {
                    TVDashboardPage(model: model, root: .dashboard(urlPath: dashboard.urlPath, viewPath: nil))
                } label: {
                    Label {
                        Text(dashboard.title)
                    } icon: {
                        Image(uiImage: dashboard.icon.image(ofSize: Self.tabIconSize, color: .white))
                            .renderingMode(.template)
                    }
                }
            }
            Tab(L10n.TvApp.Tab.settings, systemImage: "gear", value: Self.settingsTab) {
                TVSettingsView(model: model)
            }
        }
        // A pill at the top left that opens into a sidebar, which has room for any number of dashboards.
        .tabViewStyle(.sidebarAdaptable)
    }
}

#Preview {
    TVHomeView(model: .preview)
        .environmentObject(TVSession())
}
