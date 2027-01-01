import HADashboardUIKit
import SwiftUI

/// The tabs of the Marketplace's dashboard, once it loaded. Each keeps what it is narrowed down to.
struct MarketplaceDashboardView<Host: DashboardMarketplaceHost>: View {
    @Environment(\.dashboardMarketplaceStrings) private var strings
    @Environment(\.openURL) private var openURL
    @ObservedObject private var model: DashboardMarketplaceModel<Host>
    @StateObject private var actions: MarketplaceActions<Host>
    @State private var tab: MarketplaceTab
    @State private var arrangements: [MarketplaceTab: MarketplaceListArrangement]
    @State private var editMode = EditMode.inactive
    @State private var selection: Set<String> = []
    @State private var isFiltering = false
    @State private var isAdding = false
    @State private var shown: MarketplaceShownList?

    init(model: DashboardMarketplaceModel<Host>, tab: MarketplaceTab, link: MarketplaceBrowseLink?) {
        self.model = model
        self._actions = StateObject(wrappedValue: MarketplaceActions(model: model))
        self._tab = State(initialValue: tab)
        var arrangement = MarketplaceListArrangement()
        if let link {
            arrangement.apply(link)
        }
        self._arrangements = State(initialValue: [tab: arrangement])
    }

    private var all: [MarketplaceRepository] {
        model.repositories ?? []
    }

    private var arrangement: Binding<MarketplaceListArrangement> {
        Binding(
            get: { arrangements[tab] ?? MarketplaceListArrangement() },
            set: { arrangements[tab] = $0 }
        )
    }

    private var request: MarketplaceShownList.Request {
        .init(
            tab: tab,
            arrangement: arrangement.wrappedValue,
            revision: model.revision,
            words: ObjectIdentifier(strings)
        )
    }

    /// The list of the tab, `nil` until it was made: another tab's is none of this one's.
    private var shownList: MarketplaceShownList? {
        shown.flatMap { $0.tab == tab ? $0 : nil }
    }

    var body: some View {
        let sections = shownList?.sections ?? []
        return list(sections)
            .navigationTitle(DashboardMarketplaceStrings.marketplaceName)
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItemGroup(placement: .topBarTrailing) {
                    if editMode.isEditing {
                        selectionMenu(sections)
                    } else {
                        toolbar
                    }
                }
            }
            .environment(\.editMode, $editMode)
            .task(id: request) {
                let made = await MarketplaceShownList.make(request, of: all, words: strings.listWords)
                if !Task.isCancelled {
                    shown = made
                }
            }
            .refreshable { await model.reload() }
            .marketplaceActions(actions)
            .sheet(isPresented: $isFiltering) {
                MarketplaceFiltersSheet(
                    filters: arrangement.filters,
                    tab: tab,
                    types: model.types,
                    categories: shownList?.categories ?? [],
                    connectivity: shownList?.connectivity ?? []
                )
            }
            .marketplaceAddFromLink(isPresented: $isAdding, model: model)
            .onChange(of: tab) { _ in
                stopSelecting()
            }
    }

    @ViewBuilder
    private func list(_ sections: [MarketplaceListSection]) -> some View {
        let list = HAInsetList(selection: $selection) {
            Section {
                tabs
            }
            .listRowBackground(Color.clear)
            .listRowInsets(EdgeInsets())
            if all.isEmpty {
                empty
            } else if let shownList {
                if tab == .discover {
                    MarketplaceDiscoverSections(picks: shownList.picks, actions: actions) { link in
                        arrangements[.browse, default: MarketplaceListArrangement()].apply(link)
                        tab = .browse
                    }
                } else {
                    MarketplaceListSections(
                        sections: sections,
                        tab: tab,
                        newCount: all.filter(\.isNew).count,
                        actions: actions
                    )
                }
            } else {
                Section {
                    ProgressView()
                        .frame(maxWidth: .infinity)
                }
                .listRowBackground(Color.clear)
            }
        }
        if tab == .discover || all.isEmpty {
            list
        } else {
            list.searchable(
                text: arrangement.search,
                prompt: Text(strings.dashboardSearch(shownList?.count ?? all.count))
            )
        }
    }

    private var tabs: some View {
        let updates = all.filter { $0.hasUpdate && !$0.isUpdateSkipped }.count
        return Picker(DashboardMarketplaceStrings.marketplaceName, selection: $tab) {
            ForEach(MarketplaceTab.allCases, id: \.self) { tab in
                if tab == .installed, updates > 0 {
                    Text(verbatim: "\(strings.name(of: tab)) (\(updates))")
                        .accessibilityLabel("\(strings.name(of: tab)), \(strings.tabsUpdates(updates))")
                        .tag(tab)
                } else {
                    Text(strings.name(of: tab))
                        .tag(tab)
                }
            }
        }
        .pickerStyle(.segmented)
        .labelsHidden()
    }

    private var empty: some View {
        Section {
            HAEmptyStateView(
                icon: .storeIcon,
                heading: strings.dashboardEmptyHeader,
                description: strings.dashboardEmptyText
            ) {
                Button(strings.commonLearnMore, action: openDocumentation)
                    .buttonStyle(.haCompact(.brand, appearance: .plain))
            }
            .frame(maxWidth: .infinity)
        }
    }

    // MARK: - The bar

    @ViewBuilder
    private var toolbar: some View {
        Button {
            isAdding = true
        } label: {
            Label(strings.tabsAddFromLink, systemSymbol: .plus)
        }
        if tab != .discover, !all.isEmpty {
            Button {
                isFiltering = true
            } label: {
                Label(
                    strings.filters,
                    systemSymbol: arrangement.wrappedValue.filters.isEmpty
                        ? .line3HorizontalDecreaseCircle : .line3HorizontalDecreaseCircleFill
                )
            }
            MarketplaceArrangementMenu(arrangement: arrangement)
        }
        Menu {
            if tab == .installed, all.contains(where: \.isInstalled) {
                Section {
                    Button {
                        editMode = .active
                    } label: {
                        Label(strings.enterSelectionMode, systemSymbol: .checkmarkCircle)
                    }
                }
            }
            Button(action: openDocumentation) {
                Label(strings.menuDocumentation, systemSymbol: .questionmarkCircle)
            }
            Button {
                actions.open(.customRepositories)
            } label: {
                Label(strings.menuCustomRepositories, systemSymbol: .link)
            }
            Button {
                Task { await actions.openDownloadSource() }
            } label: {
                Label(strings.menuDownloadSource, systemSymbol: .icloudAndArrowDown)
            }
            let newCount = all.filter(\.isNew).count
            if newCount > 0 {
                Button {
                    actions.dismissAllNew(count: newCount)
                } label: {
                    Label(strings.menuDismiss, systemSymbol: .checkmarkCircle)
                }
            }
        } label: {
            Label(strings.menu, systemSymbol: .ellipsis)
        }
    }

    /// The bar's menu while repositories are selected: whom, and to uninstall them.
    private func selectionMenu(_ sections: [MarketplaceListSection]) -> some View {
        Menu {
            Button(strings.selectAll) {
                selection = Set(sections.flatMap(\.repositories).map(\.id))
            }
            Button(strings.selectNone) {
                selection = []
            }
            Button(strings.commonUninstall, role: .destructive) {
                let selected = all.filter { selection.contains($0.id) }
                Task { await actions.uninstall(selected, onStart: stopSelecting) }
            }
            .disabled(selection.isEmpty || actions.isChecking)
            Button(strings.exitSelectionMode, action: stopSelecting)
        } label: {
            Label(strings.menu, systemSymbol: .checkmarkCircleFill)
        }
    }

    private func stopSelecting() {
        selection = []
        editMode = .inactive
    }

    private func openDocumentation() {
        if let address = URL(string: "https://www.home-assistant.io/integrations/marketplace") {
            openURL(address)
        }
    }
}

#Preview {
    let host = DashboardMarketplacePreviewFixtures.host()
    return NavigationStack {
        DashboardMarketplacePage(host: host, tab: .installed)
    }
    .marketplaceDestination(host: host)
    .environmentObject(host.context)
}
