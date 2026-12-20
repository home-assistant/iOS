import HADashboardUI
import SwiftUI

/// The user's profile (`ha-panel-profile`), drawn the way the app's settings are: its general and
/// security tabs as a segmented control over one list, each card of the frontend's a section of it.
/// The address names the tab it opens on: `/profile/general` or `/profile/security`.
public struct DashboardProfilePage<
    Host: DashboardPanelsHost,
    BarItems: ToolbarContent,
    MenuItems: ToolbarContent
>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @StateObject private var model: DashboardProfileModel<Host>
    @State private var tab: ProfileTab

    private let title: String
    private let barItems: BarItems
    private let menuItems: MenuItems

    public init(
        host: Host,
        address: String?,
        title: String,
        @ToolbarContentBuilder barItems: () -> BarItems,
        @ToolbarContentBuilder menuItems: () -> MenuItems
    ) {
        self._model = StateObject(wrappedValue: DashboardProfileModel(host: host))
        self._tab = State(initialValue: ProfileTab(address: address))
        self.title = title
        self.barItems = barItems()
        self.menuItems = menuItems()
    }

    public var body: some View {
        NavigationStack {
            Group {
                if let user = model.user {
                    List {
                        Section {
                            Picker(title, selection: $tab) {
                                Text(strings.profileGeneral).tag(ProfileTab.general)
                                Text(strings.profileSecurity).tag(ProfileTab.security)
                            }
                            .pickerStyle(.segmented)
                            .labelsHidden()
                        }
                        .listRowBackground(Color.clear)
                        .listRowInsets(EdgeInsets())
                        switch tab {
                        case .general:
                            DashboardProfileGeneralSections(model: model, user: user)
                        case .security:
                            DashboardProfileSecuritySections(model: model, user: user)
                        }
                    }
                    .listStyle(.insetGrouped)
                    .refreshable {
                        await load(tab)
                    }
                } else if model.hasFailed {
                    HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.errorLabel) {}
                } else {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .navigationTitle(title)
            .navigationBarTitleDisplayMode(.large)
            .dashboardBarStyle()
            .toolbar {
                barItems
                menuItems
            }
        }
        .alert(
            model.failure?.title ?? "",
            isPresented: Binding(get: { model.failure != nil }, set: {
                if !$0 {
                    model.failure = nil
                }
            }),
            presenting: model.failure
        ) { _ in
            Button(strings.okLabel, role: .cancel) {}
        } message: { failure in
            if let message = failure.message {
                Text(message)
            }
        }
        .modifier(model.host.surroundings())
        .task {
            await model.loadUser()
        }
        .task(id: tab) {
            await load(tab)
        }
    }

    private func load(_ tab: ProfileTab) async {
        switch tab {
        case .general:
            await model.loadPreferences()
        case .security:
            await model.loadUser()
            await model.loadTokens()
        }
    }
}

#Preview {
    DashboardProfilePage(host: DashboardPanelsPreviewHost(), address: "/profile/general", title: "Profile") {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    } menuItems: {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .ellipsis)
        }
    }
}
