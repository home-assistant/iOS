import Combine
import Shared
import SwiftUI

struct SettingsView: View {
    /// A screen of the settings the path holds. The app's own settings are one of them because their
    /// rows push by value: pushed by view, they would stay over every screen opened from them.
    private enum PushedScreen: Hashable {
        /// The app's own settings, behind their row in Home Assistant's.
        case companion
        case item(SettingsItem)
    }

    private enum Constants {
        static let macSidebarRowHeight: CGFloat = 32
        static let macSidebarBottomPadding: CGFloat = DesignSystem.Spaces.three
        #if os(macOS)
        static let macSidebarMinWidth: CGFloat = 220
        static let macSidebarIdealWidth: CGFloat = 260
        static let macSidebarMaxWidth: CGFloat = 360
        #endif
    }

    @State private var macSidebarSelection: MacSettingsSidebarSelection?
    @State private var showAbout = false
    @State private var whatsNewRelease: WhatsNewRelease?
    @State private var showsMigrationAnnouncement = false
    @State private var testFlightMessage: TestFlightMessage?
    @State private var isShowingTranslationKeys = prefs.bool(forKey: "showTranslationKeys")
    @State private var searchText = ""
    @Environment(\.dismiss) private var dismiss
    @Environment(\.appSettingsPresenter) private var appSettingsPresenter
    #if os(iOS)
    /// What the native home's server said of itself and its user when it last changed: which of Home
    /// Assistant's pages there are.
    @State private var homeAssistantSnapshot: HomeAssistantSnapshot?
    @ObservedObject private var nativeHome: NativeHomeState
    /// What Home Assistant's pages present grows out of, inside the settings.
    @Namespace private var settingsNamespace
    #endif
    @ObservedObject private var watchSignIn = AppleWatchSignInStore.shared
    /// The page of Home Assistant's that was asked for and has no native version yet.
    @State private var unavailableHomeAssistantPage: String?
    /// The screens pushed over the first one.
    @State private var path: [PushedScreen] = []
    @EnvironmentObject private var viewControllerProvider: ViewControllerProvider
    @StateObject private var serversObserver = ServersObserver()
    @StateObject private var recentAlerts: RecentServerAlertsObserver

    #if os(macOS)
    /// `recentAlerts` is injectable so tests and previews decide whether an alert is recent.
    init(
        macSidebarSelection: MacSettingsSidebarSelection? = .item(.general),
        recentAlerts: RecentServerAlertsObserver? = nil
    ) {
        self._macSidebarSelection = State(initialValue: macSidebarSelection)
        self._recentAlerts = StateObject(wrappedValue: recentAlerts ?? RecentServerAlertsObserver())
    }
    #else
    /// `recentAlerts` is injectable so tests and previews decide whether an alert is recent, and
    /// `nativeHome` so they decide whether the native home is on.
    init(
        macSidebarSelection: MacSettingsSidebarSelection? = .item(.general),
        recentAlerts: RecentServerAlertsObserver? = nil,
        nativeHome: NativeHomeState? = nil
    ) {
        self._macSidebarSelection = State(initialValue: macSidebarSelection)
        self._recentAlerts = StateObject(wrappedValue: recentAlerts ?? RecentServerAlertsObserver())
        self._nativeHome = ObservedObject(wrappedValue: nativeHome ?? .shared)
    }
    #endif

    var body: some View {
        Group {
            #if os(macOS)
            macOSView
            #else
            if Current.isMac {
                macOSView
            } else {
                iOSView
            }
            #endif
        }
        .onAppear {
            isShowingTranslationKeys = prefs.bool(forKey: "showTranslationKeys")
        }
        .task {
            await recentAlerts.refresh()
        }
    }

    // MARK: - macOS Split View

    #if os(macOS)
    private var macOSView: some View {
        NavigationSplitView {
            macOSSidebarContent
                .navigationSplitViewColumnWidth(
                    min: Constants.macSidebarMinWidth,
                    ideal: Constants.macSidebarIdealWidth,
                    max: Constants.macSidebarMaxWidth
                )
        } detail: {
            NavigationStack {
                macOSDetail
            }
            // A stack per sidebar entry, so a screen pushed under one entry is not left showing under the
            // next one the user picks.
            .id(macSidebarSelection)
        }
        .onChange(of: serversObserver.servers.map(\.identifier)) { identifiers in
            if case let .server(identifier) = macSidebarSelection, !identifiers.contains(identifier) {
                macSidebarSelection = .item(.general)
            }
        }
    }
    #else
    private var macOSView: some View {
        // Use navigation view since navigation stack has bugs on Mac Catalyst
        // such as no back buttons for navigated views
        NavigationView {
            macOSSidebarContent
            macOSDetail
        }
        .navigationViewStyle(.columns)
        // A screen asked for from another window (the native home's search) is selected.
        .onReceive(SettingsSceneRequest.shared.$item) { item in
            guard let item else {
                return
            }
            macSidebarSelection = .item(item)
            SettingsSceneRequest.shared.item = nil
        }
    }
    #endif

    @ViewBuilder
    private var macOSDetail: some View {
        switch macSidebarSelection {
        case let .item(item):
            item.destinationView
        case let .server(identifier):
            if let server = serversObserver.servers.first(where: { $0.identifier == identifier }) {
                ConnectionSettingsView(server: server)
            } else {
                macOSPlaceholder
            }
        case .serverSwitching:
            ServerSwitchingSettingsView()
        case .serverIdentity:
            ServerIdentityExplanationView(conflictingServers: serversObserver.serverIdentityConflicts)
        case nil:
            macOSPlaceholder
        }
    }

    /// The native Mac app takes the system sidebar as it comes: its material, its selection and its
    /// search field. Catalyst has no such list style, so there the sidebar is drawn by hand.
    private var macOSSidebarContent: some View {
        List(selection: $macSidebarSelection) {
            if isSearching {
                searchResultsContent(includesHomeAssistantPages: false)
            } else {
                // A recent alert puts Alerts above everything else.
                settingsSections(
                    SettingsSection.groupsAboveServers(hasRecentAlert: recentAlerts.hasRecentAlert),
                    matching: nil
                )

                // Servers section
                settingsSection(header: L10n.Settings.ConnectionSection.serversHeader) {
                    ServersListView(macSidebarSelection: macSidebarSelection)
                }

                if isShowingTranslationKeys {
                    translationKeysWarningSection
                }

                // Settings items grouped by user objective
                settingsSections(
                    SettingsSection.groupsBelowServers(hasRecentAlert: recentAlerts.hasRecentAlert),
                    matching: nil
                )
            }
            #if !os(macOS)
            Color.clear
                .frame(height: Constants.macSidebarBottomPadding)
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
                .listRowBackground(Color.clear)
            #endif
        }
        #if os(macOS)
        .listStyle(.sidebar)
        .labelStyle(MacSettingsSidebarLabelStyle())
        .searchable(text: $searchText, placement: .sidebar, prompt: Text(L10n.Settings.Search.prompt))
        .navigationTitle(L10n.Settings.NavigationBar.title)
        #else
        .listStyle(.plain)
        .environment(\.defaultMinListRowHeight, Constants.macSidebarRowHeight)
        .labelStyle(MacSettingsSidebarLabelStyle())
        .scrollContentBackground(.hidden)
        .background(Color(uiColor: .secondarySystemBackground).ignoresSafeArea())
        .searchable(text: $searchText, prompt: Text(L10n.Settings.Search.prompt))
        .navigationTitle(L10n.Settings.NavigationBar.title)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                if serversObserver.servers.count > 1 {
                    EditButton()
                }
            }
        }
        #endif
    }

    private var macOSPlaceholder: some View {
        Image(.casita)
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(height: 100)
    }

    // MARK: - iOS List View

    #if !os(macOS)
    private var iOSView: some View {
        iOSStack
            .onReceive(homeAssistantUpdates) { homeAssistantSnapshot = $0 }
    }

    private var iOSStack: some View {
        NavigationStack(path: $path) {
            Group {
                // App Labs native home: Home Assistant's own settings first, the app's behind a row.
                if homeAssistantPageGroups.isEmpty {
                    iOSListContent(isRoot: true)
                } else {
                    homeAssistantSettingsContent
                }
            }
            .navigationDestination(for: PushedScreen.self) { screen in
                switch screen {
                case .companion:
                    iOSListContent(isRoot: false)
                case let .item(item):
                    item.destinationView
                }
            }
        }
        // What Home Assistant's pages present (an entity's details, the alert for what has no native
        // version) is presented over the settings, while the native home under them stands down.
        .modify { view in
            if let viewModel = nativeHomeViewModel {
                view
                    .modifier(viewModel.presentations(transitionNamespace: settingsNamespace))
                    .haSoftTopEdge()
                    .onAppear { viewModel.router.isCoveredBySettings = true }
                    .onDisappear { viewModel.router.isCoveredBySettings = false }
            } else {
                view
            }
        }
        // A screen asked for from elsewhere (the native home's search) is shown straight away.
        .onReceive(requestedItems) { item in
            guard let item else {
                return
            }
            path = [.item(item)]
            appSettingsPresenter?.requestedItem = nil
        }
    }

    /// The screens asked for, each once the presenter holds it. A published value is announced
    /// before it is stored: cleared from inside the announcement, the request came back when the
    /// value landed, and the settings opened on that screen every time after.
    private var requestedItems: AnyPublisher<SettingsItem?, Never> {
        appSettingsPresenter?.$requestedItem.receive(on: DispatchQueue.main).eraseToAnyPublisher()
            ?? Empty().eraseToAnyPublisher()
    }

    /// Home Assistant's settings as the native home lists them: its pages by group, with the app's
    /// own settings behind one row where the frontend lists the app it runs in. A search here finds
    /// both.
    private var homeAssistantSettingsContent: some View {
        HAInsetList {
            if isSearching {
                searchResultsContent(includesHomeAssistantPages: true)
            } else {
                // `ha-config-dashboard`: the repairs waiting and the updates to install, above the pages.
                if let viewModel = nativeHomeViewModel {
                    DashboardConfigSummarySections(host: viewModel)
                        .nativeHomeEnvironment(viewModel)
                }
                homeAssistantPageSections(matching: nil) { index in
                    // `dashboard_external_settings`: after the first group, as the frontend has it.
                    if index == 0 {
                        Section {
                            NavigationLink(value: PushedScreen.companion) {
                                Label {
                                    VStack(alignment: .leading) {
                                        Text(FrontendStrings.uiPanelConfigDashboardCompanionMain)
                                        Text(FrontendStrings.uiPanelConfigDashboardCompanionSecondary)
                                            .font(.footnote)
                                            .foregroundStyle(.secondary)
                                    }
                                } icon: {
                                    MaterialDesignIconsImage(icon: .cellphoneCogIcon, size: SettingsItem.iconSize)
                                }
                            }
                        }
                    }
                }
            }
        }
        .modifier(SettingsListChrome(
            title: L10n.Settings.NavigationBar.title,
            isRoot: true,
            searchText: $searchText,
            unavailablePage: $unavailableHomeAssistantPage
        ))
    }

    private func iOSListContent(isRoot: Bool) -> some View {
        HAInsetList {
            if isSearching {
                searchResultsContent(includesHomeAssistantPages: false)
            } else {
                // A recent alert puts Alerts above everything else.
                settingsSections(
                    SettingsSection.groupsAboveServers(hasRecentAlert: recentAlerts.hasRecentAlert),
                    matching: nil
                )

                // Servers section
                Section(
                    header: Text(L10n.Settings.ConnectionSection.serversHeader),
                    footer: Text(L10n.Settings.ConnectionSection.serversReorderFooter)
                ) {
                    ServersListView()
                }
                .environment(\.defaultMinListRowHeight, 60)

                if isShowingTranslationKeys {
                    translationKeysWarningSection
                }

                // Settings items grouped by user objective
                settingsSections(SettingsSection.groupsAboveTrailingRows, matching: nil)

                if AppMigrationAnnouncement.isRelevant {
                    Section {
                        Button {
                            showsMigrationAnnouncement = true
                        } label: {
                            settingsItemLabel(.transferToNewApp)
                        }
                    }
                }

                if let latestRelease = WhatsNewEngine().latestRelease() {
                    // What's New
                    Section {
                        Button {
                            whatsNewRelease = latestRelease
                        } label: {
                            settingsItemLabel(.whatsNew)
                        }
                    }
                }

                if let latestMessage = TestFlightCommunicationEngine().latestMessage() {
                    // Beta Tester Updates
                    Section {
                        Button {
                            testFlightMessage = latestMessage
                        } label: {
                            Label {
                                Text(L10n.Settings.TestFlightCommunication.title)
                            } icon: {
                                Image(systemSymbol: .testtube2)
                            }
                        }
                    }
                }

                // About
                Section {
                    Button {
                        showAbout = true
                    } label: {
                        Label {
                            Text(L10n.Settings.NavigationBar.AboutButton.title)
                        } icon: {
                            Image(systemSymbol: .infoCircle)
                        }
                    }
                }

                // Alerts (unless a recent one moved them to the top) and App Labs sit below every other
                // row, experiments last.
                settingsSections(
                    SettingsSection.groupsBelowTrailingRows(hasRecentAlert: recentAlerts.hasRecentAlert),
                    matching: nil
                )
            }
        }
        .accessibilityIdentifier(AccessibilityIdentifier.settingsList.rawValue)
        .modifier(SettingsListChrome(
            title: isRoot ? L10n.Settings.NavigationBar.title : FrontendStrings.uiPanelConfigDashboardCompanionMain,
            isRoot: isRoot,
            searchText: $searchText,
            unavailablePage: $unavailableHomeAssistantPage
        ))
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                if serversObserver.servers.count > 1 {
                    EditButton()
                }
            }
        }
        .sheet(isPresented: $showAbout) {
            NavigationStack {
                aboutViewContent
            }
        }
        .sheet(isPresented: $showsMigrationAnnouncement) {
            AppMigrationAnnouncementView { AppMigrationAnnouncement.markSeen() }
        }
        .sheet(item: $whatsNewRelease) { release in
            WhatsNewView(release: release) {
                WhatsNewEngine().markSeen(release)
            }
        }
        .sheet(item: $testFlightMessage) { message in
            TestFlightCommunicationView(message: message) {
                TestFlightCommunicationEngine().markSeen(message)
            }
        }
    }
    #endif

    private var translationKeysWarningSection: some View {
        Section {
            VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                Label {
                    Text(verbatim: "Translation keys are visible")
                        .font(.headline)
                } icon: {
                    Image(systemSymbol: .exclamationmarkTriangleFill)
                        .foregroundColor(.orange)
                }

                Text(
                    verbatim: "Debug strings is enabled, so app text is showing localization keys instead of translated labels."
                )
                .font(.subheadline)
                .foregroundColor(.secondary)

                Button {
                    disableTranslationKeys()
                } label: {
                    Text(verbatim: "Disable debug strings")
                }
            }
            .padding(.vertical, DesignSystem.Spaces.one)
        }
    }

    private func disableTranslationKeys() {
        prefs.set(false, forKey: "showTranslationKeys")
        isShowingTranslationKeys = false
    }

    // MARK: - Sections & Search

    private var trimmedSearchQuery: String {
        searchText.trimmingCharacters(in: .whitespaces)
    }

    private var isSearching: Bool {
        !trimmedSearchQuery.isEmpty
    }

    /// - Parameter includesHomeAssistantPages: whether Home Assistant's pages are among the results
    ///   shown: only what is shown counts.
    private func hasSearchResults(includesHomeAssistantPages: Bool) -> Bool {
        if SettingsItem.servers.matches(searchQuery: trimmedSearchQuery) {
            return true
        }
        if !serverSearchResults.isEmpty {
            return true
        }
        #if os(iOS)
        if includesHomeAssistantPages,
           Self.homeAssistantPagesMatch(homeAssistantPageGroups, searchQuery: trimmedSearchQuery)
           || !foundSubpages.isEmpty {
            return true
        }
        #endif
        return SettingsSection.allCases.contains { !$0.items(matching: trimmedSearchQuery).isEmpty }
    }

    #if os(iOS)
    /// Whether a search finds one of Home Assistant's pages.
    static func homeAssistantPagesMatch(_ groups: [[ConfigDashboardPage]], searchQuery: String) -> Bool {
        !homeAssistantPages(groups, matching: searchQuery).isEmpty
    }

    /// The groups of Home Assistant's pages with something to show: every one, or in a search the
    /// ones it finds. The automations' page stays for the blueprints' row that comes after it, which
    /// can be found when the page itself is not.
    static func homeAssistantPages(
        _ groups: [[ConfigDashboardPage]],
        matching searchQuery: String?,
        blueprintsTitle: String = FrontendStrings.uiPanelConfigBlueprintCaption
    ) -> [[ConfigDashboardPage]] {
        groups.map { pages in
            pages.filter { page in
                isShown(page, searchQuery: searchQuery)
                    || (page == .automations && blueprintsMatch(searchQuery: searchQuery, title: blueprintsTitle))
            }
        }
        .filter { !$0.isEmpty }
    }

    /// Whether a page's own row is shown: always in the list, and in a search when it finds it.
    static func isShown(_ page: ConfigDashboardPage, searchQuery: String?) -> Bool {
        searchQuery.map { page.matches(searchQuery: $0) } ?? true
    }
    #endif

    private var serverConnectionContentMatches: [SettingsSearchEntry] {
        guard isSearching else { return [] }
        return ConnectionSettingsView.settingsSearchEntries.filter { $0.matches(searchQuery: trimmedSearchQuery) }
    }

    private var serverSearchResults: [Server] {
        guard isSearching else { return [] }
        if !serverConnectionContentMatches.isEmpty {
            return serversObserver.servers
        }
        return serversObserver.servers.filter { $0.info.name.localizedStandardContains(trimmedSearchQuery) }
    }

    private var serverContentSubtitle: String? {
        let matched = serverConnectionContentMatches
        guard !matched.isEmpty else { return nil }
        return matched.prefix(3).map(\.title).joined(separator: ", ")
    }

    @ViewBuilder
    private func searchResultsContent(includesHomeAssistantPages: Bool) -> some View {
        if hasSearchResults(includesHomeAssistantPages: includesHomeAssistantPages) {
            // Servers live in their own list normally (including the Catalyst sidebar, where the
            // item is not "visible"), so surface them as plain rows when searching: the servers
            // screen itself plus every server whose name or connection settings match the query.
            let serverResults = serverSearchResults
            if SettingsItem.servers.matches(searchQuery: trimmedSearchQuery) || !serverResults.isEmpty {
                Section {
                    // The native sidebar lists the servers themselves; the servers screen's own rows are
                    // labels there, so the screen is left out of its results.
                    #if !os(macOS)
                    if SettingsItem.servers.matches(searchQuery: trimmedSearchQuery) {
                        settingsItemRow(.servers, searchQuery: trimmedSearchQuery)
                    }
                    #endif
                    ForEach(serverResults, id: \.identifier) { server in
                        MacSettingsSidebarLink(destination: ConnectionSettingsView(server: server)) {
                            serverSearchRow(server: server)
                        }
                        .tag(MacSettingsSidebarSelection.server(server.identifier))
                        .macSettingsSidebarRow(isSelected: macSidebarSelection == .server(server.identifier))
                    }
                }
            }
            #if os(iOS)
            if includesHomeAssistantPages {
                homeAssistantPageSections(matching: trimmedSearchQuery)
                homeAssistantSubpagesSection
            }
            #endif
            settingsSections(SettingsSection.allCases, matching: trimmedSearchQuery)
        } else {
            noSearchResultsSection
        }
    }

    #if os(iOS)

    // MARK: - Home Assistant's settings (App Labs native home)

    /// The native home of the server on screen, while the App Labs native home is on: what Home
    /// Assistant's pages are read through.
    private var nativeHomeViewModel: NativeHomeViewModel? {
        guard nativeHome.isEnabled, !Current.isMac else {
            return nil
        }
        return (appSettingsPresenter?.appCoordinator?.frontend as? NativeHomeFrontend)?.viewModel
    }

    /// The pages of Home Assistant's settings, by group, while the App Labs native home is on and
    /// the server on screen is known: what the frontend's settings list, for an administrator.
    private var homeAssistantPageGroups: [[ConfigDashboardPage]] {
        // What the server said last, as followed below: Settings opened before it answered fills in.
        Self.homeAssistantPageGroups(hass: homeAssistantSnapshot ?? nativeHomeViewModel?.context.hass)
    }

    /// The pages of Home Assistant's settings for what a server said of itself and its user: none
    /// until it has said.
    static func homeAssistantPageGroups(hass: HomeAssistantSnapshot?) -> [[ConfigDashboardPage]] {
        guard let hass else {
            return []
        }
        return NativeSettingsPage.listedGroups(components: hass.components, isAdmin: hass.user?.isAdmin == true)
    }

    /// What the native home on screen says of its server and user, as it changes.
    private var homeAssistantUpdates: AnyPublisher<HomeAssistantSnapshot?, Never> {
        guard let viewModel = nativeHomeViewModel else {
            return Just(nil).eraseToAnyPublisher()
        }
        return viewModel.context.$hass.map(Optional.some).eraseToAnyPublisher()
    }

    /// Home Assistant's pages, a section per group under one header, or the ones whose name
    /// matches a search.
    @ViewBuilder
    private func homeAssistantPageSections(
        matching searchQuery: String?,
        @ViewBuilder after: @escaping (Int) -> some View = { _ in EmptyView() }
    ) -> some View {
        let groups = Self.homeAssistantPages(homeAssistantPageGroups, matching: searchQuery)
        ForEach(Array(groups.enumerated()), id: \.offset) { index, pages in
            Section {
                ForEach(pages, id: \.self) { page in
                    if Self.isShown(page, searchQuery: searchQuery) {
                        homeAssistantPageRow(page, searchQuery: searchQuery)
                    }
                    if page == .automations {
                        blueprintsRow(searchQuery: searchQuery)
                    }
                }
            } header: {
                // In a search the pages sit among the app's own, and say whose they are.
                if index == 0, searchQuery != nil {
                    Text(L10n.NativeHome.Settings.HomeAssistant.header)
                }
            }
            after(index)
        }
    }

    /// The pages under Home Assistant's own that a search finds, such as the backups under the
    /// system's. The blueprints have their row after the automations'.
    private var foundSubpages: [NativeSettingsSubpage] {
        let hass = homeAssistantSnapshot ?? nativeHomeViewModel?.context.hass
        return NativeSettingsSubpage.found(trimmedSearchQuery, in: NativeSettingsSubpage.listed(hass: hass))
            .filter { $0 != .blueprints }
    }

    @ViewBuilder
    private var homeAssistantSubpagesSection: some View {
        let pages = foundSubpages
        if let viewModel = nativeHomeViewModel, !pages.isEmpty {
            Section {
                ForEach(pages, id: \.self) { page in
                    if let nativePage = NativeSettingsPage(address: page.address) {
                        NavigationLink {
                            NativeSettingsPageView(viewModel: viewModel, page: nativePage)
                                .nativeHomeEnvironment(viewModel)
                        } label: {
                            Label {
                                Text(page.title)
                                    .haTextStyle(.primary)
                            } icon: {
                                MaterialDesignIconsImage(icon: page.icon, size: SettingsItem.iconSize)
                            }
                        }
                    }
                }
            } header: {
                // Said once, over the first of Home Assistant's pages.
                if !Self.homeAssistantPagesMatch(homeAssistantPageGroups, searchQuery: trimmedSearchQuery) {
                    Text(L10n.NativeHome.Settings.HomeAssistant.header)
                }
            }
        }
    }

    /// A page of Home Assistant's settings: pushed when the app draws it, otherwise said to have no
    /// native version yet.
    @ViewBuilder
    private func homeAssistantPageRow(_ page: ConfigDashboardPage, searchQuery: String?) -> some View {
        if let viewModel = nativeHomeViewModel, let nativePage = NativeSettingsPage(address: page.path) {
            NavigationLink {
                NativeSettingsPageView(viewModel: viewModel, page: nativePage)
                    .nativeHomeEnvironment(viewModel)
            } label: {
                homeAssistantPageLabel(page, searchQuery: searchQuery)
            }
        } else {
            Button {
                unavailableHomeAssistantPage = page.title
            } label: {
                HStack {
                    homeAssistantPageLabel(page, searchQuery: searchQuery)
                    Spacer(minLength: DesignSystem.Spaces.one)
                    // Every page leads somewhere, as a link of the list does.
                    Image(systemSymbol: .chevronRight)
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.tertiary)
                }
            }
        }
    }

    /// Whether the blueprints' row is shown: always in the list, and in a search when their name
    /// is what was searched for.
    static func blueprintsMatch(
        searchQuery: String?,
        title: String = FrontendStrings.uiPanelConfigBlueprintCaption
    ) -> Bool {
        searchQuery.map { title.localizedStandardContains($0) } ?? true
    }

    /// The blueprints' page, after the automations': the frontend reaches it from a tab of theirs
    /// and lists it nowhere in its settings. A search shows it when it is what was searched for.
    @ViewBuilder
    private func blueprintsRow(searchQuery: String?) -> some View {
        let title = FrontendStrings.uiPanelConfigBlueprintCaption
        if let viewModel = nativeHomeViewModel,
           let page = NativeSettingsPage(address: AutomationsRoute.blueprints.address),
           Self.blueprintsMatch(searchQuery: searchQuery) {
            NavigationLink {
                NativeSettingsPageView(viewModel: viewModel, page: page)
                    .nativeHomeEnvironment(viewModel)
            } label: {
                Label {
                    Text(title)
                        .haTextStyle(.primary)
                } icon: {
                    MaterialDesignIconsImage(icon: NativeSettingsSubpage.blueprints.icon, size: SettingsItem.iconSize)
                }
            }
        }
    }

    private func homeAssistantPageLabel(_ page: ConfigDashboardPage, searchQuery: String?) -> some View {
        Label {
            VStack(alignment: .leading) {
                Text(page.title)
                    .haTextStyle(.primary)
                // Found by what the page is about, it says so.
                if let searchQuery, !page.title.localizedStandardContains(searchQuery) {
                    Text(page.summary)
                        .font(.footnote)
                        .haTextStyle(.secondary)
                }
            }
        } icon: {
            MaterialDesignIconsImage(icon: page.icon, size: SettingsItem.iconSize)
        }
    }
    #endif

    private func serverSearchRow(server: Server) -> some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.half) {
            HomeAssistantAccountRowView(server: server, isCompact: Current.isMac)
            if let serverContentSubtitle {
                Text(serverContentSubtitle)
                    .font(.footnote)
                    .foregroundColor(.secondary)
            }
        }
    }

    private func settingsSections(_ sections: [SettingsSection], matching searchQuery: String?) -> some View {
        ForEach(sections, id: \.self) { section in
            let items = searchQuery.map { section.items(matching: $0) } ?? section.items
            if !items.isEmpty {
                settingsSection(header: section.header) {
                    ForEach(items, id: \.self) { item in
                        settingsItemRow(item, searchQuery: searchQuery)
                    }
                }
            }
        }
    }

    /// A group whose header is nil renders as a plain section: its single entry already names
    /// itself, so a header would only repeat it.
    @ViewBuilder
    private func settingsSection(
        header: String?,
        @ViewBuilder content: () -> some View
    ) -> some View {
        if let header {
            headedSettingsSection(header: header, content: content)
        } else {
            Section {
                content()
            }
        }
    }

    @ViewBuilder
    private func headedSettingsSection(
        header: String,
        @ViewBuilder content: () -> some View
    ) -> some View {
        #if os(macOS)
        Section(header: Text(header)) {
            content()
        }
        #else
        if Current.isMac {
            Section {
                Text(header)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.secondary)
                    .padding(.top, DesignSystem.Spaces.two)
                    .padding(.bottom, DesignSystem.Spaces.half)
                    .listRowInsets(EdgeInsets(
                        top: 0,
                        leading: DesignSystem.Spaces.two,
                        bottom: 0,
                        trailing: DesignSystem.Spaces.two
                    ))
                    .listRowSeparator(.hidden)
                    .listRowBackground(Color.clear)
                    .accessibilityAddTraits(.isHeader)
                content()
            }
        } else {
            Section(header: Text(header)) {
                content()
            }
        }
        #endif
    }

    @ViewBuilder
    private func settingsItemRow(_ item: SettingsItem, searchQuery: String? = nil) -> some View {
        let subtitle = searchQuery.flatMap { item.contentMatchesSubtitle(searchQuery: $0) } ?? item.subtitle
        if item == .help {
            Button {
                if let url = URL(string: "https://companion.home-assistant.io") {
                    openURLInBrowser(url, viewControllerProvider.viewController)
                }
            } label: {
                HStack {
                    settingsItemLabel(item, subtitle: subtitle)
                    Spacer()
                    item.accessoryIcon
                }
            }
            .macSettingsSidebarRow()
        } else if Current.isMac {
            // The Catalyst sidebar lives in a `NavigationView`, which value-based links don't
            // support, so it keeps the eager destination.
            MacSettingsSidebarLink(destination: item.destinationView) {
                settingsItemLabel(item, subtitle: subtitle)
            }
            .tag(MacSettingsSidebarSelection.item(item))
            .macSettingsSidebarRow(isSelected: macSidebarSelection == .item(item))
        } else {
            // Value-based, resolved by `navigationDestination(for:)` in `iOSView`, so
            // `item.destinationView` — and every destination's stored properties with it — is only
            // constructed on navigation instead of for every row on every list evaluation.
            NavigationLink(value: PushedScreen.item(item)) {
                settingsItemLabel(item, subtitle: subtitle)
            }
            .accessibilityIdentifier(item.accessibilityIdentifier)
        }
    }

    private var noSearchResultsSection: some View {
        Section {
            VStack(spacing: DesignSystem.Spaces.two) {
                Image(systemSymbol: .magnifyingglass)
                    .font(.title2)
                    .foregroundColor(.secondary)
                Text(L10n.Settings.Search.NoResults.title(trimmedSearchQuery))
                    .font(.headline)
                Text(L10n.Settings.Search.NoResults.subtitle)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            .frame(maxWidth: .infinity)
            .multilineTextAlignment(.center)
            .padding(.vertical, DesignSystem.Spaces.two)
        }
        .listRowBackground(Color.clear)
    }

    private func settingsItemLabel(_ item: SettingsItem, subtitle: String? = nil) -> some View {
        let watchSignInCount = item == .watch ? watchSignIn.pending().count : 0
        let subtitle = watchSignInCount > 0 ? L10n.Settings.AppleWatch.SignIn.needed : subtitle
        return Label {
            HStack {
                VStack(alignment: .leading) {
                    HStack(spacing: DesignSystem.Spaces.one) {
                        Text(item.title)
                            .fontWeight(
                                Current.isMac && macSidebarSelection == .item(item) ? .semibold : .regular
                            )
                            .lineLimit(Current.isMac ? 1 : nil)
                        if item == .remindersSync {
                            LabsBadge()
                        }
                    }
                    if let subtitle {
                        Text(subtitle)
                            .haFont(.footnote)
                            .foregroundColor(.secondary)
                            // A Mac sidebar keeps its rows to one line unless told otherwise.
                            .lineLimit(nil)
                    }
                }
                if watchSignInCount > 0 {
                    Spacer()
                    Text(watchSignInCount.formatted())
                        .font(.footnote.bold())
                        .foregroundStyle(.white)
                        .frame(minWidth: 24, minHeight: 24)
                        .background(.red, in: Capsule())
                        .accessibilityHidden(true)
                }
            }
        } icon: {
            if Current.isMac {
                item.icon(size: MacSettingsSidebarLabelStyle.iconSize)
            } else {
                item.icon
            }
        }
        .haThemedFont()
    }

    #if !os(macOS)
    private var aboutViewContent: some View {
        AboutView()
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton {
                        showAbout = false
                    }
                }
            }
    }
    #endif
}

#Preview {
    SettingsView()
        .injectingViewControllerProvider()
}
