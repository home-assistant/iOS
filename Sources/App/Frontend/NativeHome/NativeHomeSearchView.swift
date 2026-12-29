import HADashboardUIKit
import Shared
import SwiftUI

/// A search of the server: its pages, the settings, its entities, and for an administrator its
/// devices and areas. The app's side of the frontend's quick bar (`ha-quick-bar`), in the style
/// of an iOS search.
///
/// A result is opened where the native home has it: an entity's details, an area's view, a page,
/// a screen of the settings. What has no native version yet is said.
///
/// It is the tab bar's search tab, with its field in the tab bar, or a sheet when it is opened
/// from a menu.
struct NativeHomeSearchView: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    /// As the search tab: goes back to the tab the search was opened from, for a page a result
    /// opens to show there. `nil` in a sheet, which closes instead.
    var leaveTab: (() -> Void)?
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appSettingsPresenter) private var appSettingsPresenter
    @State private var query = ""
    @State private var scope: NativeHomeSearchScope = .all
    @State private var isSearchPresented = true
    /// What was asked for and has no native version yet.
    @State private var unavailable: String?
    /// Everything the search can find, gathered when it opens.
    @State private var items: [DashboardSearchItem] = []

    /// How long the sheet takes to go away before what a result opens is shown.
    private static let dismissDelay: TimeInterval = 0.35

    var body: some View {
        let hass = viewModel.context.hass
        let results = DashboardSearch.results(items.filter { scope.kinds.contains($0.kind) }, matching: query)
        let sections = DashboardSearchKind.allCases.compactMap { kind -> (
            DashboardSearchKind,
            [DashboardSearchItem]
        )? in
            let found = results.filter { $0.kind == kind }
            return found.isEmpty ? nil : (kind, found)
        }
        NavigationStack {
            List {
                ForEach(sections, id: \.0) { kind, found in
                    Section(kind.sectionTitle) {
                        ForEach(found) { item in
                            row(item)
                        }
                    }
                }
            }
            .overlay {
                if sections.isEmpty, !query.isEmpty, #available(iOS 17.0, *) {
                    ContentUnavailableView.search(text: query)
                }
            }
            .modify { view in
                if leaveTab != nil {
                    // The tab's own field, in the tab bar.
                    view.searchable(text: $query, prompt: Text(L10n.NativeHome.Search.prompt))
                } else if #available(iOS 17.0, *) {
                    view.searchable(
                        text: $query,
                        isPresented: $isSearchPresented,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: Text(L10n.NativeHome.Search.prompt)
                    )
                } else {
                    view.searchable(
                        text: $query,
                        placement: .navigationBarDrawer(displayMode: .always),
                        prompt: Text(L10n.NativeHome.Search.prompt)
                    )
                }
            }
            .searchScopes($scope) {
                ForEach(NativeHomeSearchScope.available(isAdmin: hass.user?.isAdmin == true), id: \.self) { scope in
                    Text(scope.title).tag(scope)
                }
            }
            .navigationTitle(FrontendStrings.uiComponentsDataTableSearch)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if leaveTab == nil {
                    ToolbarItem(placement: .cancellationAction) {
                        CloseButton {
                            dismiss()
                        }
                    }
                }
            }
            .alert(
                L10n.NativeHome.Unsupported.title,
                isPresented: Binding(get: { unavailable != nil }, set: { if !$0 { unavailable = nil } }),
                presenting: unavailable
            ) { _ in
                Button(L10n.okLabel, role: .cancel) {}
            } message: { name in
                Text(L10n.NativeHome.Unsupported.feature(name))
            }
        }
        // Again each time it is on screen, as a tab stays alive between visits, and whenever what it
        // finds changes: opened before the server answered, it fills in once it has.
        .task(id: Self.indexKey(viewModel: viewModel)) {
            items = Self.index(viewModel: viewModel)
        }
    }

    /// Everything the search can find.
    static func index(viewModel: NativeHomeViewModel) -> [DashboardSearchItem] {
        viewModel.sidebarSearchItems()
            + NativeHomeSearchSettings.items(hass: viewModel.context.hass)
            + DashboardSearch.items(entities: viewModel.context.states.all, presenter: viewModel.context.presenter)
    }

    /// What the index is made from, in short: it is made again when this changes. The native home
    /// draws the dashboards again whenever any of it does, which is when this is read again.
    static func indexKey(viewModel: NativeHomeViewModel) -> [String] {
        let hass = viewModel.context.hass
        return [
            hass.user?.id ?? "",
            String(hass.user?.isAdmin == true),
            hass.components.sorted().joined(separator: ","),
            String(hass.states.count),
            String(hass.areas.count),
            String(hass.devices.count),
            String(viewModel.context.states.all.count),
            viewModel.sidebarSearchItems().map(\.title).joined(separator: ","),
        ]
    }

    private func row(_ item: DashboardSearchItem) -> some View {
        Button {
            open(item)
        } label: {
            Label {
                VStack(alignment: .leading) {
                    Text(item.title)
                        .foregroundStyle(Color.primary)
                    if let secondary = item.secondary {
                        Text(secondary)
                            .font(.footnote)
                            // A button tints what it holds; the line under the title stays grey.
                            .foregroundStyle(Color(uiColor: .secondaryLabel))
                    }
                }
            } icon: {
                if let icon = item.icon {
                    MaterialDesignIconsImage(icon: icon, size: 24)
                }
            }
        }
    }

    private func open(_ item: DashboardSearchItem) {
        let router = viewModel.router
        switch item.target {
        case let .entity(entityId):
            // As any other way to an entity: a camera opens in the player, and what has no native
            // details is said.
            let context = viewModel.context
            if leaveTab != nil {
                // Over the search, which stays where it was under the details.
                context.perform(.moreInfo(entityId: entityId))
            } else {
                close { context.perform(.moreInfo(entityId: entityId)) }
            }
        case let .area(areaId):
            close { router.navigate(to: "areas-\(areaId)") }
        case let .page(path):
            close { router.open(address: path) }
        case let .device(deviceId):
            // The device's page is one of the settings' the app draws, pushed like the others.
            close { router.openPage(RegistriesRoute.device(deviceId: deviceId).address) }
        case let .setting(id):
            if let page = NativeHomeSearchSettings.homeAssistantPage(id) {
                if NativeSettingsPage(address: page.path) != nil {
                    // A page the app draws is pushed over the page the search was opened from.
                    close { router.openPage(page.path) }
                } else {
                    unavailable = page.title
                }
            } else if let settingsItem = NativeHomeSearchSettings.appItem(id) {
                close { appSettingsPresenter?.presentSettings(item: settingsItem) }
            }
        }
    }

    /// Closes the search (or leaves its tab), then opens what was picked once it is gone.
    private func close(then open: @escaping @MainActor () -> Void) {
        if let leaveTab {
            leaveTab()
        } else {
            dismiss()
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.dismissDelay) {
            open()
        }
    }
}

#Preview {
    NativeHomeSearchView(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
}
