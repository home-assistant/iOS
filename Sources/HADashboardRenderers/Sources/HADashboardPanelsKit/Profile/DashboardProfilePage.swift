import HADashboardUIKit
import SwiftUI

/// The user's profile (`ha-panel-profile`), drawn the way the app's settings are: who is signed in,
/// their theme, and rows leading to its other pages. The address names the page it opens on, as
/// `/profile/security` does. What the frontend keeps per browser has no place in the app and is
/// left out.
///
/// A change is saved to the server at once, the whole value under its key as the frontend saves it,
/// and the host reads the pages' wording and theme again after it.
public struct DashboardProfilePage<
    Host: DashboardPanelsHost,
    BarItems: ToolbarContent,
    MenuItems: ToolbarContent
>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @StateObject private var model: DashboardProfileModel<Host>
    /// Whether the page the address names is open above the first one.
    @State private var showsAddressedPage: Bool

    private let addressedPage: DashboardProfileSubpage?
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
        let addressedPage = DashboardProfileSubpage(address: address)
        self.addressedPage = addressedPage
        self._showsAddressedPage = State(initialValue: addressedPage != nil)
        self.title = title
        self.barItems = barItems()
        self.menuItems = menuItems()
    }

    public var body: some View {
        NavigationStack {
            Group {
                if let user = model.user {
                    HAInsetList {
                        DashboardProfileUserSection(model: model, user: user)
                        if model.hasLoadedPreferences {
                            DashboardProfileThemeSections(model: model)
                        } else {
                            Section {
                                ProgressView()
                                    .frame(maxWidth: .infinity)
                            }
                        }
                        Section {
                            ForEach(DashboardProfileSubpage.allCases) { subpage in
                                DashboardProfileNavigationRow(model: model, subpage: subpage)
                            }
                        }
                    }
                    .refreshable {
                        await load()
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
            .navigationDestination(isPresented: $showsAddressedPage) {
                if let addressedPage {
                    DashboardProfileSubpageView(model: model, subpage: addressedPage)
                }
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
            await load()
        }
    }

    private func load() async {
        await model.loadUser()
        await model.loadPreferences()
    }
}

#Preview {
    DashboardProfilePage(host: DashboardPanelsPreviewHost(), address: "/profile", title: "Profile") {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .bell)
        }
    } menuItems: {
        ToolbarItem(placement: .topBarTrailing) {
            Image(systemSymbol: .ellipsis)
        }
    }
}
