import CarPlay
import Combine
import GRDB
import HAKit
import PromiseKit
import Shared

class CarPlaySceneDelegate: UIResponder {
    private var interfaceController: CPInterfaceController?
    private var entitiesSubscriptionToken: HACancellable?
    private var quickAccessEntitiesSubscriptionTokens: [HACancellable?] = []

    private var domainsListTemplate: (any CarPlayTemplateProvider)?
    private var serversListTemplate: (any CarPlayTemplateProvider)?
    private var quickAccessListTemplate: (any CarPlayTemplateProvider)?
    private var areasZonesListTemplate: (any CarPlayTemplateProvider)?
    private var camerasTemplate: CarPlayCamerasTemplate?
    /// Quick Access folders promoted to their own tab, keyed by folder id.
    private var folderTabTemplates: [String: any CarPlayTemplateProvider] = [:]
    /// The dashboards shown as tabs, by tab.
    private var dashboardTemplates: [CarPlayDashboardTab: CarPlayDashboardTemplate] = [:]
    /// What the dashboard tabs are drawn from, one for each server they are on.
    private var dashboardSessions: [String: CarPlayDashboardSession] = [:]
    private var includedDomains: [Domain] = Domain.carPlaySupported + [.camera]

    var allTemplates: [any CarPlayTemplateProvider] {
        [
            quickAccessListTemplate,
            areasZonesListTemplate,
            domainsListTemplate,
            camerasTemplate,
            serversListTemplate,
        ].compactMap({ $0 }) + Array(folderTabTemplates.values) + Array(dashboardTemplates.values)
    }

    /// Templates fed by the Quick Access per-server entity subscriptions: the Quick Access tab and
    /// every folder tab (folder items live inside the Quick Access configuration).
    private var quickAccessStateTemplates: [any CarPlayTemplateProvider] {
        [quickAccessListTemplate].compactMap({ $0 }) + Array(folderTabTemplates.values)
    }

    private var cachedConfig: CarPlayConfig?
    private var configObservation: AnyDatabaseCancellable?
    private var latestStates: HACachedStates?
    private var latestStatesServerId: String?
    private var latestQuickAccessStatesPerServer: [String: HACachedStates] = [:]
    private var quickAccessSubscriptionKey: [String: [String]] = [:]

    deinit {
        entitiesSubscriptionToken?.cancel()
        quickAccessEntitiesSubscriptionTokens.forEach({ $0?.cancel() })
    }

    func setup() {
        CarPlayDisplay.connect(scale: interfaceController?.carTraitCollection.displayScale ?? 0)
        rebuildIfPreferredServerChanged()
        observeCarPlayConfigChanges()
        subscribeToEntitiesChanges()
    }

    private func setTemplates(config: CarPlayConfig?, isRetry: Bool = false) {
        var visibleTemplates: [any CarPlayTemplateProvider] = []
        if let config {
            let tabFolders: [MagicItem] = config.tabFolders ?? []
            subscribeToQuickAccessEntitiesChanges(configEntities: config.quickAccessItems + tabFolders)
            guard hasConfigChanged(config, comparedTo: cachedConfig) else { return }
            let previousTabs = cachedConfig?.tabs
            let previousFolderTabSignature = folderTabSignature(config: cachedConfig)
            cachedConfig = config

            // Content-only changes (quick access items, layout, add/edit visibility) don't alter the tab
            // structure, so refresh the existing providers instead of replacing the root template. Replacing
            // the root mid-transition (e.g. while the in-car add item flow is dismissing its confirmation and
            // popping back) fails silently and leaves the CarPlay screen blank. Folder tabs bake their name
            // and icon into the tab bar, so a change to those requires a rebuild too.
            if previousTabs == config.tabs, previousFolderTabSignature == folderTabSignature(config: config) {
                updateTemplates()
                return
            }

            // Tabs can be removed from the configuration while their template instances are still
            // cached on the scene delegate. Clear those references before rebuilding so hidden
            // tabs stop receiving replays and state updates through `allTemplates`.
            if !config.tabs.contains(.quickAccess) {
                quickAccessListTemplate = nil
            }
            if !config.tabs.contains(.areas) {
                areasZonesListTemplate = nil
            }
            if !config.tabs.contains(.domains) {
                domainsListTemplate = nil
            }
            // Rebuilding the tab replaces its player too, so it must not keep playing without one.
            camerasTemplate?.stopPlayback()
            camerasTemplate = nil
            if !config.tabs.contains(.settings) {
                serversListTemplate = nil
            }
            // Folder tabs always rebuild so they pick up the folder's current name and icon.
            folderTabTemplates = [:]
            dashboardTemplates = [:]

            visibleTemplates = config.tabs.compactMap { tab in
                // CarPlay opens the first one. The others are drawn when they are opened, for the images
                // of tabs nobody looks at not to hold up the one on screen.
                let isOpened = tab == config.tabs.first
                switch tab {
                case .quickAccess:
                    buildQuickAccessTab(isOpened: isOpened)
                    return quickAccessListTemplate
                case .areas:
                    areasZonesListTemplate = CarPlayAreasZonesTemplate.build()
                    return areasZonesListTemplate
                case .domains:
                    domainsListTemplate = CarPlayDomainsListTemplate.build()
                    return domainsListTemplate
                case .cameras:
                    camerasTemplate = CarPlayCamerasTemplate.build(isOpened: isOpened)
                    return camerasTemplate
                case .settings:
                    buildServerTab()
                    return serversListTemplate
                case let .folder(folderId):
                    guard let folder = config.folder(withId: folderId) else {
                        Current.Log.error("CarPlay folder tab references missing folder \(folderId); skipping tab")
                        return nil
                    }
                    let provider = CarPlayQuickAccessTemplate.buildFolderTab(folder: folder, isOpened: isOpened)
                    folderTabTemplates[folderId] = provider
                    return provider
                case let .dashboard(dashboard):
                    return buildDashboardTab(dashboard, isOpened: isOpened)
                }
            }
        } else {
            subscribeToQuickAccessEntitiesChanges(configEntities: [])
            // Clear the cache so a config appearing later always rebuilds instead of matching a stale tab
            // comparison.
            cachedConfig = nil
            folderTabTemplates = [:]
            dashboardTemplates = [:]
            domainsListTemplate = nil
            areasZonesListTemplate = nil
            camerasTemplate?.stopPlayback()
            camerasTemplate = nil
            // The same tabs the settings on the phone show before anything is configured.
            let home = CarPlayTab.home.dashboard.flatMap { buildDashboardTab($0, isOpened: true) }
            buildQuickAccessTab(isOpened: home == nil)
            buildServerTab()
            visibleTemplates = [
                home,
                quickAccessListTemplate,
                serversListTemplate,
            ].compactMap { $0 }
        }
        stopUnusedDashboardSessions()

        // CarPlay rejects tab bars with more templates than the system maximum.
        let maximumTabCount = CPTabBarTemplate.maximumTabCount
        if visibleTemplates.count > maximumTabCount {
            Current.Log
                .error("CarPlay tab count \(visibleTemplates.count) exceeds maximum \(maximumTabCount); truncating")
            let hiddenTemplates = visibleTemplates.suffix(visibleTemplates.count - maximumTabCount)
            visibleTemplates = Array(visibleTemplates.prefix(maximumTabCount))
            folderTabTemplates = folderTabTemplates.filter { _, provider in
                !hiddenTemplates.contains(where: { $0.template == provider.template })
            }
        }

        let tabBar = CPTabBarTemplate(templates: visibleTemplates.map { templateProvider in
            templateProvider.template
        })
        setInterfaceControllerForChildren()
        let completion = rootTemplateCompletion(config: config, isRetry: isRetry)
        interfaceController?.setRootTemplate(tabBar, animated: true, completion: completion)
        updateTemplates()
        // The selected-server subscription may already have usable data when tabs are rebuilt.
        // Replay it so controls/areas do not flash empty while waiting for the next cache event.
        replaySelectedServerStates()
        // Folder tabs consume the quick access per-server snapshots; replay them so freshly built
        // folder tabs don't flash empty entity rows.
        replayQuickAccessStates()
    }

    func rootTemplateCompletion(config: CarPlayConfig?, isRetry: Bool) -> (Bool, Error?) -> Void {
        { [weak self] _, error in
            self?.handleRootTemplateCompletion(error: error, config: config, isRetry: isRetry)
        }
    }

    func handleRootTemplateCompletion(error: Error?, config: CarPlayConfig?, isRetry: Bool) {
        guard let error else { return }
        Current.Log.error("CarPlay failed to replace the root template: \(error)")
        // The previous root is still on screen, and the cached config would make the same config look
        // unchanged. Forget it and retry once, after whatever transition was in the way has settled.
        cachedConfig = nil
        guard !isRetry else { return }
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) { [weak self] in
            guard let self, cachedConfig == nil else { return }
            setTemplates(config: config, isRetry: true)
        }
    }

    /// `CarPlayConfig`'s synthesized equality compares `MagicItem`s by identity only, which misses
    /// content edits such as items added inside a folder or customization changes. Compare item
    /// content hashes as well so those edits refresh the templates live.
    private func hasConfigChanged(_ config: CarPlayConfig, comparedTo cached: CarPlayConfig?) -> Bool {
        guard let cached else { return true }
        return config != cached
            || config.quickAccessItems.map(\.contentHash) != cached.quickAccessItems.map(\.contentHash)
            || config.tabFolders?.map(\.contentHash) != cached.tabFolders?.map(\.contentHash)
    }

    /// Signature of the folder tabs' display metadata (name/icon), which is baked into the tab bar
    /// at build time and therefore requires a rebuild when it changes.
    private func folderTabSignature(config: CarPlayConfig?) -> [String] {
        guard let config else { return [] }
        return config.tabs.compactMap(\.folderId).map { folderId in
            let folder = config.folder(withId: folderId)
            return [
                folderId,
                folder?.displayText ?? "",
                folder?.customization?.icon ?? "",
            ].joined(separator: "|")
        }
    }

    private func buildQuickAccessTab(isOpened: Bool) {
        quickAccessListTemplate = CarPlayQuickAccessTemplate.build(isOpened: isOpened)
        // Quick access keeps a separate per-server cache for its mixed-server entities,
        // so restore that snapshot immediately when the template is recreated.
        replayQuickAccessStates()
    }

    private func buildServerTab() {
        serversListTemplate = CarPlayServersListTemplate.build()
        // So it can reload in case of server changes
        (serversListTemplate as? CarPlayServersListTemplate)?.sceneDelegate = self
    }

    private func buildDashboardTab(_ dashboard: CarPlayDashboardTab, isOpened: Bool) -> CarPlayDashboardTemplate? {
        let server = dashboard.serverId.map { Current.servers.server(forServerIdentifier: $0) }
            ?? CarPlayPreferredServer.current
        guard let server else {
            Current.Log.error("CarPlay dashboard tab \(dashboard.path) has no server; skipping tab")
            return nil
        }
        let serverId = server.identifier.rawValue
        let session = dashboardSessions[serverId] ?? CarPlayDashboardSession(server: server)
        dashboardSessions[serverId] = session
        session.start()
        let template = CarPlayDashboardTemplate(tab: dashboard, session: session, isOpened: isOpened)
        dashboardTemplates[dashboard] = template
        return template
    }

    /// A tab that follows the server selected in the CarPlay settings is made for one server, so the
    /// tabs are made again when another one is selected.
    private func rebuildIfPreferredServerChanged() {
        dashboardSessions.values.forEach { $0.start() }
        guard let current = CarPlayPreferredServer.current?.identifier.rawValue else { return }
        let followsPreferredServer = dashboardTemplates.contains { tab, template in
            tab.serverId == nil && template.serverId != current
        }
        if followsPreferredServer {
            cachedConfig = nil
        }
    }

    private func stopUnusedDashboardSessions() {
        let used = Set(dashboardTemplates.values.map(\.serverId))
        for (serverId, session) in dashboardSessions where !used.contains(serverId) {
            session.stop()
            dashboardSessions[serverId] = nil
        }
    }

    private func setInterfaceControllerForChildren() {
        dashboardTemplates.values.forEach { $0.interfaceController = interfaceController }
        domainsListTemplate?.interfaceController = interfaceController
        serversListTemplate?.interfaceController = interfaceController
        quickAccessListTemplate?.interfaceController = interfaceController
        areasZonesListTemplate?.interfaceController = interfaceController
        camerasTemplate?.interfaceController = interfaceController
        for var folderTemplate in folderTabTemplates.values {
            folderTemplate.interfaceController = interfaceController
        }
    }

    @objc private func updateTemplates() {
        allTemplates.forEach { $0.update() }
    }

    private func subscribeToEntitiesChanges() {
        guard let server = CarPlayPreferredServer.current else { return }
        entitiesSubscriptionToken?.cancel()
        latestStates = nil
        latestStatesServerId = nil
        camerasTemplate?.selectServer(id: server.identifier.rawValue)

        var filter: [String: Any] = [:]
        if server.info.version > .canSubscribeEntitiesChangesWithFilter {
            filter = [
                "include": [
                    "domains": includedDomains.map(\.rawValue),
                ],
            ]
        }

        guard let api = Current.api(for: server) else {
            Current.Log.error("No API available to subscribe to CarPlay entities for server \(server.identifier)")
            return
        }

        // Guarantee fresh data
        api.connection.disconnect()
        entitiesSubscriptionToken = api.connection.caches.states(filter)
            .subscribe { [weak self] _, states in
                self?.latestStates = states
                self?.latestStatesServerId = server.identifier.rawValue
                self?.allTemplates.forEach {
                    $0.entitiesStateChange(serverId: server.identifier.rawValue, entities: states)
                }
            }
        // HAKit doesn't reconnect by itself after a disconnect we asked for, nor when subscribing.
        api.connectWebSocketIfNeeded()
    }

    // Quick access entities may not be from the same server that is selected as default in CarPlay
    private func subscribeToQuickAccessEntitiesChanges(configEntities: [MagicItem]) {
        // Folder items live one level deep; include their children so entities inside folders
        // (rendered in folder tabs and pushed folder lists) receive state updates too.
        var entityItems: [MagicItem] = []
        for item in configEntities {
            if item.type == .entity {
                entityItems.append(item)
            }
            for child in item.items ?? [] where child.type == .entity {
                entityItems.append(child)
            }
        }
        let entityItemsByServer = Dictionary(grouping: entityItems, by: \.serverId)
        let subscriptionKey = entityItemsByServer.mapValues { items in
            Array(Set(items.map(\.id))).sorted()
        }

        guard subscriptionKey != quickAccessSubscriptionKey else {
            replayQuickAccessStates()
            return
        }

        quickAccessSubscriptionKey = subscriptionKey
        quickAccessEntitiesSubscriptionTokens.forEach({ $0?.cancel() })
        quickAccessEntitiesSubscriptionTokens = []

        guard !entityItems.isEmpty else {
            Current.Log.info("No quick access entities to subscribe to")
            latestQuickAccessStatesPerServer = [:]
            return
        }

        let servers = Set(entityItemsByServer.keys)
        latestQuickAccessStatesPerServer = latestQuickAccessStatesPerServer.filter { servers.contains($0.key) }

        entityItemsByServer.forEach { serverId, serverEntityItems in
            guard let server = Current.servers.all.first(where: { $0.identifier.rawValue == serverId }) else { return }
            guard let api = Current.api(for: server) else {
                Current.Log
                    .error("No API available to subscribe to CarPlay quick access entities for server \(serverId)")
                return
            }

            var filter: [String: Any] = [:]
            if server.info.version > .canSubscribeEntitiesChangesWithFilter {
                filter = [
                    "include": [
                        "entities": serverEntityItems.map(\.id),
                    ],
                ]
            }

            api.connectWebSocketIfNeeded()
            quickAccessEntitiesSubscriptionTokens.append(
                api.connection.caches.states(filter)
                    .subscribe { [weak self] _, states in
                        self?.latestQuickAccessStatesPerServer[serverId] = states
                        self?.quickAccessStateTemplates.forEach {
                            $0.entitiesStateChange(serverId: serverId, entities: states)
                        }
                    }
            )
        }
    }

    private func replayQuickAccessStates() {
        for (serverId, states) in latestQuickAccessStatesPerServer {
            quickAccessStateTemplates.forEach { $0.entitiesStateChange(serverId: serverId, entities: states) }
        }
    }

    private func replaySelectedServerStates() {
        guard let latestStates, let latestStatesServerId else { return }

        [
            areasZonesListTemplate,
            domainsListTemplate,
            camerasTemplate,
            serversListTemplate,
        ].compactMap({ $0 }).forEach {
            $0.entitiesStateChange(serverId: latestStatesServerId, entities: latestStates)
        }
    }

    private func observeCarPlayConfigChanges() {
        configObservation?.cancel()
        let observation = ValueObservation.tracking { db in
            try CarPlayConfig.fetchOne(db)
        }
        configObservation = observation.start(
            in: Current.database(),
            onError: { error in
                Current.Log.error("CarPlay config observation failed with error: \(error)")
            },
            onChange: { [weak self] carPlayConfig in
                // Observation uses main queue https://swiftpackageindex.com/groue/grdb.swift/v6.29.3/documentation/grdb/valueobservation#ValueObservation-Scheduling
                self?.setTemplates(config: carPlayConfig)
            }
        )
    }
}

// MARK: - CPTemplateApplicationSceneDelegate

extension CarPlaySceneDelegate: CPTemplateApplicationSceneDelegate {
    func templateApplicationScene(
        _ templateApplicationScene: CPTemplateApplicationScene,
        didConnect interfaceController: CPInterfaceController
    ) {
        self.interfaceController = interfaceController
        self.interfaceController?.delegate = self
    }

    /// CarPlay's video player doesn't put the app in the background, but leaving the app does.
    func sceneDidEnterBackground(_ scene: UIScene) {
        dashboardSessions.values.forEach { $0.cameras.stopPlayback() }
        camerasTemplate?.stopPlayback()
    }

    func sceneDidDisconnect(_ scene: UIScene) {
        dashboardSessions.values.forEach { $0.stop() }
        camerasTemplate?.stopPlayback()
    }

    func sceneWillEnterForeground(_ scene: UIScene) {
        setup()
    }
}

extension CarPlaySceneDelegate: CPInterfaceControllerDelegate {
    func templateWillDisappear(_ aTemplate: CPTemplate, animated: Bool) {
        allTemplates.forEach { $0.templateWillDisappear(template: aTemplate) }
    }

    func templateWillAppear(_ aTemplate: CPTemplate, animated: Bool) {
        if quickAccessStateTemplates.contains(where: { $0.template == aTemplate }) {
            replayQuickAccessStates()
        }
        if domainsListTemplate?.template == aTemplate || areasZonesListTemplate?.template == aTemplate {
            // Navigating back to controls/areas does not guarantee a fresh websocket emission.
            // Reusing the latest selected-server snapshot keeps those tabs populated.
            replaySelectedServerStates()
        }
        allTemplates.forEach { $0.templateWillAppear(template: aTemplate) }
    }
}
