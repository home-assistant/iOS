import Foundation
import Shared
import SwiftUI

struct AppMenuBarCommands: Commands {
    private var appName: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleDisplayName") as? String ?? "Home Assistant"
    }

    private static var settingsTitle: String {
        #if os(macOS)
        L10n.Menu.Application.settings
        #else
        L10n.Menu.Application.preferences
        #endif
    }

    var body: some Commands {
        CommandGroup(replacing: .appInfo) {
            Button(L10n.Menu.Application.about(appName)) {
                Current.sceneManager.activateAnyScene(for: .about)
            }
        }

        CommandGroup(after: .appInfo) {
            if Current.updater.isSupported {
                Button(L10n.Updater.CheckForUpdatesMenu.title) {
                    guard let appDelegate = AppDelegate.shared else { return }
                    appDelegate.checkForUpdate(appDelegate)
                }
            }
        }

        CommandGroup(replacing: .appSettings) {
            Button(Self.settingsTitle) {
                Current.sceneManager.activateAnyScene(for: .settings)
            }
            .keyboardShortcut(",", modifiers: .command)
        }

        CommandGroup(replacing: .help) {
            Button(L10n.Menu.Help.help(appName)) {
                openURLInBrowser(URL(string: "https://companion.home-assistant.io")!, nil)
            }
        }
    }
}

/// Controls macOS and iPadOS menu bar items for the main app window.
///
/// UIKit re-evaluates the commands graph whenever it rebuilds the main menu — which on iOS also
/// happens while enumerating keyboard shortcuts for key events. The menu tree is therefore built
/// from a cache that `DataSource` fills off the main thread, and is skipped entirely on iPhone,
/// where no menu bar exists to show it.
struct MainWindowGroupCommands: Commands {
    /// The Entities menu only appears where a menu bar exists. On iPhone it would never be shown,
    /// but UIKit would still build the whole tree during keyboard-shortcut lookup on every key
    /// event, hanging the main thread on large setups.
    private static let showsEntitiesMenu: Bool = {
        #if os(macOS)
        true
        #else
        Current.isMac || UIDevice.current.userInterfaceIdiom == .pad
        #endif
    }()

    @StateObject private var dataSource: DataSource

    init(dataSource: @escaping @autoclosure () -> DataSource = DataSource()) {
        _dataSource = StateObject(wrappedValue: dataSource())
    }

    var body: some Commands {
        if Self.showsEntitiesMenu {
            CommandMenu(L10n.MainWindowGroupCommands.Entities.title) {
                areasCommandMenu
            }
        }
    }

    @ViewBuilder
    var areasCommandMenu: some View {
        let servers = dataSource.servers

        if servers.isEmpty {
            Text(L10n.MainWindowGroupCommands.Areas.empty)
        } else if servers.count == 1, let server = servers.first {
            areaMenus(for: server)
        } else {
            ForEach(servers) { server in
                Menu(server.name) {
                    areaMenus(for: server)
                }
            }
        }
    }

    @ViewBuilder
    func areaMenus(for server: AreasCommandServer) -> some View {
        if server.floors.isEmpty {
            Text(L10n.MainWindowGroupCommands.Areas.empty)
        } else {
            ForEach(server.floors) { floor in
                Menu(floor.name) {
                    ForEach(floor.areas) { area in
                        Menu(area.name) {
                            deviceMenus(for: area, server: server)
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    func deviceMenus(for area: AreasCommandArea, server: AreasCommandServer) -> some View {
        if area.devices.isEmpty {
            Text(L10n.MainWindowGroupCommands.Entities.empty)
        } else {
            ForEach(area.devices) { device in
                Menu(device.name) {
                    domainSections(for: device, server: server)
                    if !device.children.isEmpty {
                        Section {
                            ForEach(device.children) { child in
                                Menu(child.name) {
                                    domainSections(for: child, server: server)
                                }
                            }
                        }
                    }
                }
            }
        }
    }

    @ViewBuilder
    func domainSections(for device: AreasCommandDevice, server: AreasCommandServer) -> some View {
        ForEach(device.domains) { domain in
            Section(domain.name) {
                entityButtons(domain.entities, serverId: server.id)
            }
        }
    }

    @ViewBuilder
    func entityButtons(_ entities: [AreasCommandEntity], serverId: String) -> some View {
        ForEach(entities) { entity in
            Button(entity.name) {
                openEntity(entity.entityId, serverId: serverId)
            }
        }
    }

    func openEntity(_ entityId: String, serverId: String) {
        guard let url = AppConstants.openEntityDeeplinkURL(entityId: entityId, serverId: serverId) else {
            Current.Log.error("Failed to build entity URL for \(entityId) on server \(serverId)")
            return
        }
        handleIncoming(url: url)
    }

    private func handleIncoming(url: URL) {
        Current.sceneManager.appCoordinator.done { IncomingURLHandler(coordinator: $0).handle(url: url) }
    }

    // MARK: - Menu model

    struct AreasCommandServer: Identifiable {
        let id: String
        let name: String
        let floors: [AreasCommandFloor]
    }

    struct AreasCommandFloor: Identifiable {
        let id: String
        let name: String
        let areas: [AreasCommandArea]
    }

    private struct AreasCommandFloorKey: Hashable {
        let id: String?
        let name: String
    }

    struct AreasCommandArea: Identifiable {
        let id: String
        let name: String
        let floorId: String?
        let floorName: String?
        let devices: [AreasCommandDevice]
    }

    struct AreasCommandDevice: Identifiable {
        let id: String
        let name: String
        let domains: [AreasCommandDomain]
        let children: [AreasCommandDevice]
    }

    struct AreasCommandDomain: Identifiable {
        let id: String
        let name: String
        let entities: [AreasCommandEntity]
    }

    struct AreasCommandEntity: Identifiable {
        var id: String { entityId }
        let entityId: String
        let name: String
    }

    // MARK: - Data source

    /// Loads the Entities menu tree off the main thread and caches it, so evaluating the commands
    /// body never touches the database.
    final class DataSource: ObservableObject {
        @Published private(set) var servers: [AreasCommandServer] = []

        private let notificationCenter: NotificationCenter
        private var observer: NSObjectProtocol?

        init(
            notificationCenter: NotificationCenter = .default,
            showsEntitiesMenu: Bool = MainWindowGroupCommands.showsEntitiesMenu
        ) {
            self.notificationCenter = notificationCenter

            guard showsEntitiesMenu else { return }

            self.observer = notificationCenter.addObserver(
                forName: .appDatabaseUpdaterDidFinishRoutine,
                object: nil,
                queue: .main
            ) { [weak self] _ in
                self?.reload()
            }
            reload()
        }

        deinit {
            if let observer {
                notificationCenter.removeObserver(observer)
            }
        }

        private func reload() {
            Task { [weak self] in
                let servers = await Task.detached(priority: .utility) { DataSource.loadServers() }.value
                await self?.apply(servers)
            }
        }

        @MainActor
        private func apply(_ newServers: [AreasCommandServer]) {
            servers = newServers
        }

        /// Non-private for tests.
        static func loadServers() -> [AreasCommandServer] {
            Current.servers.all.map { server in
                let serverId = server.identifier.rawValue
                let areas: [AppArea]
                let entities: [EntityRegistryListForDisplay.Entity]
                let devices: [AppDeviceRegistry]

                do {
                    areas = try AppArea.fetchAreas(for: serverId)
                    entities = try EntityRegistryListForDisplay.Entity.config(serverId: serverId)
                    devices = try AppDeviceRegistry.config(serverId: serverId)
                } catch {
                    Current.Log
                        .error("Failed to build Areas menu for server \(serverId): \(error.localizedDescription)")
                    return AreasCommandServer(id: serverId, name: server.info.name, floors: [])
                }

                let entitiesById = Dictionary(uniqueKeysWithValues: entities.map { ($0.entityId, $0) })
                let devicesById = Dictionary(uniqueKeysWithValues: devices.map { ($0.deviceId, $0) })
                let commandAreas = areas.map { area in
                    let areaEntities = area.entities.compactMap { entitiesById[$0] }

                    return AreasCommandArea(
                        id: area.areaId,
                        name: area.name,
                        floorId: area.floorId,
                        floorName: area.floorName,
                        devices: Self.devices(from: areaEntities, areaId: area.areaId, devicesById: devicesById)
                    )
                }

                return AreasCommandServer(
                    id: serverId,
                    name: server.info.name,
                    floors: Self.floors(from: commandAreas)
                )
            }
        }

        /// Non-private for tests.
        static func floors(from areas: [AreasCommandArea]) -> [AreasCommandFloor] {
            let noFloorName = L10n.MainWindowGroupCommands.Floor.empty

            return Dictionary(grouping: areas) { area in
                AreasCommandFloorKey(id: area.floorId, name: area.floorName ?? noFloorName)
            }
            .map { floor, areas in
                AreasCommandFloor(id: floor.id ?? "no-floor", name: floor.name, areas: areas)
            }
            .sorted { lhs, rhs in
                if lhs.id == "no-floor" { return false }
                if rhs.id == "no-floor" { return true }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        }

        static func devices(
            from entities: [EntityRegistryListForDisplay.Entity],
            areaId: String,
            devicesById: [String: AppDeviceRegistry]
        ) -> [AreasCommandDevice] {
            let otherEntitiesName = L10n.MainWindowGroupCommands.OtherEntities.title
            var groups: [String: (name: String, entities: [EntityRegistryListForDisplay.Entity])] = [:]

            for entity in entities {
                let deviceId = entity.deviceId.flatMap { devicesById[$0]?.deviceId } ?? "other-entities"
                let deviceName = entity.deviceId.flatMap { devicesById[$0]?.displayName } ?? otherEntitiesName

                if var group = groups[deviceId] {
                    group.entities.append(entity)
                    groups[deviceId] = group
                } else {
                    groups[deviceId] = (deviceName, [entity])
                }
            }

            let parentIds = AppDeviceRegistry.treeParentIds(
                of: Set(groups.keys),
                inArea: areaId,
                devicesById: devicesById
            )
            for parentId in Set(parentIds.values) where groups[parentId] == nil {
                groups[parentId] = (devicesById[parentId]?.displayName ?? parentId, [])
            }
            let childIds = Dictionary(grouping: parentIds.keys) { parentIds[$0] ?? $0 }

            func device(_ deviceId: String, children: [AreasCommandDevice] = []) -> AreasCommandDevice {
                AreasCommandDevice(
                    id: deviceId,
                    name: groups[deviceId]?.name ?? deviceId,
                    domains: Self.domains(from: groups[deviceId]?.entities ?? []),
                    children: sortedDevices(children)
                )
            }

            return sortedDevices(groups.keys.filter { parentIds[$0] == nil }.map { deviceId in
                device(deviceId, children: (childIds[deviceId] ?? []).map { device($0) })
            })
        }

        private static func sortedDevices(_ devices: [AreasCommandDevice]) -> [AreasCommandDevice] {
            devices.sorted { lhs, rhs in
                if lhs.id == "other-entities" { return false }
                if rhs.id == "other-entities" { return true }
                return lhs.name.localizedCaseInsensitiveCompare(rhs.name) == .orderedAscending
            }
        }

        private static func domains(from entities: [EntityRegistryListForDisplay.Entity]) -> [AreasCommandDomain] {
            Dictionary(grouping: entities, by: { domainName(for: $0.entityId) })
                .map { domainName, entities in
                    AreasCommandDomain(
                        id: domainName,
                        name: localizedDomainName(for: domainName),
                        entities: sortedEntities(entities.map(commandEntity(from:)))
                    )
                }
                .sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }

        private static func sortedEntities(_ entities: [AreasCommandEntity]) -> [AreasCommandEntity] {
            entities.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
        }

        private static func commandEntity(from entity: EntityRegistryListForDisplay.Entity) -> AreasCommandEntity {
            AreasCommandEntity(entityId: entity.entityId, name: entityName(for: entity))
        }

        private static func domainName(for entityId: String) -> String {
            entityId.split(separator: ".", maxSplits: 1).first.map(String.init) ?? entityId
        }

        private static func localizedDomainName(for domainName: String) -> String {
            guard let domain = Domain(rawValue: domainName) else { return domainName }
            return domain.name
        }

        private static func entityName(for entity: EntityRegistryListForDisplay.Entity) -> String {
            guard let name = entity.name, !name.isEmpty else { return entity.entityId }
            return name
        }
    }
}
