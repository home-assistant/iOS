import Foundation
import Shared
import SwiftUI
import WatchKit

// MARK: - On-watch editing

extension WatchHomeViewModel {
    /// Edits are applied locally first (so they work offline) and pushed to the phone — the source of
    /// truth — only when it's immediately reachable, matching `WatchServerSync.request()`. The mutation
    /// methods below mirror the iPhone `WatchConfigurationViewModel`; they run on the main thread
    /// (SwiftUI event handlers) and are deliberately not actor-isolated so they can be called from
    /// `onMove`/`onDelete` closures and from callback closures, just like the iPhone view model.
    var isPhoneReachable: Bool {
        Communicator.shared.currentReachability == .immediatelyReachable
    }

    // MARK: Servers

    /// Whether the configured items span more than one server (folders have no server).
    var hasMultipleConfiguredServers: Bool {
        Set(configuredServerIds).count > 1
    }

    private var configuredServerIds: [String] {
        watchConfig.items.flatMap { item -> [String] in
            item.type == .folder ? (item.items ?? []).map(\.serverId) : [item.serverId]
        }.filter { !$0.isEmpty && !hiddenServerIds.contains($0) }
    }

    /// The server name to show as a subtitle for an item, only when the config spans multiple servers.
    func serverName(for item: MagicItem) -> String? {
        guard hasMultipleConfiguredServers, item.type != .folder, !item.serverId.isEmpty else { return nil }
        return Current.servers.server(forServerIdentifier: item.serverId)?.info.name
    }

    // MARK: What is shown

    var visibleItems: [VisibleMagicItem] {
        watchConfig.items.visible(hidingServerIds: hiddenServerIds)
    }

    func visibleItems(inFolder folderId: String) -> [VisibleMagicItem] {
        guard let index = folderIndex(withId: folderId) else { return [] }
        return (watchConfig.items[index].items ?? []).visible(hidingServerIds: hiddenServerIds)
    }

    // MARK: Root-level mutations (mirror iPhone WatchConfigurationViewModel)

    // Moving and deleting go by an item's place among the visible ones.

    func addItem(_ item: MagicItem, info: MagicItem.Info?) {
        watchConfig.items.append(item)
        seedInfo(info, for: item)
    }

    /// Asks whether to add an entity the user came across to the favorites, or says that it is one of them
    /// already. `nil` for an entity the watch has nothing to show of.
    @MainActor
    func addFavoritePrompt(entityId: String, serverId: String) -> WatchHoldPrompt? {
        guard let domain = Domain(entityId: entityId), Domain.watchAddable.contains(domain) else { return nil }
        let item = MagicItem(id: entityId, serverId: serverId, type: .entity)
        let info = info(for: item)
        let name = item.name(info: info)
        guard !watchConfig.hasItem(forEntityId: entityId, serverId: serverId) else {
            return .init(title: L10n.Watch.Home.AddFavorite.alreadyAdded(name), cancelLabel: L10n.okLabel)
        }
        return .init(
            title: L10n.Watch.Home.AddFavorite.title(name),
            actions: [
                .init(label: L10n.Watch.Config.Edit.addButton) { [weak self] in
                    self?.addItem(item, info: info)
                    self?.saveConfig()
                    WKInterfaceDevice.current().play(.success)
                },
            ],
            cancelLabel: L10n.cancelLabel
        )
    }

    /// What holding a favorite offers: to edit it, or to remove it from the favorites. A complication is made
    /// on the iPhone and has nothing to edit here, as in `WatchConfigItemEditView`.
    @MainActor
    func favoritePrompt(
        for entry: VisibleMagicItem,
        inFolder folderId: String? = nil,
        onEdit: @escaping @MainActor () -> Void
    ) -> WatchHoldPrompt {
        let item = entry.item
        let edit = WatchHoldPromptAction(label: FrontendStrings.uiCommonEdit, perform: onEdit)
        let remove = WatchHoldPromptAction(
            label: L10n.Watch.Home.Favorite.remove,
            role: .destructive
        ) { [weak self] in
            withAnimation {
                self?.removeItem(item, at: entry.index, inFolder: folderId)
            }
            self?.saveConfig()
            WKInterfaceDevice.current().play(.success)
        }
        return .init(
            title: item.name(info: info(for: item)),
            actions: item.type == .complication ? [remove] : [edit, remove],
            cancelLabel: L10n.cancelLabel
        )
    }

    func addFolder(named name: String, iconName: String?) {
        let folder = MagicItem(
            id: UUID().uuidString,
            serverId: "",
            type: .folder,
            customization: .init(
                iconColor: Color.haPrimary.hex(),
                icon: iconName,
                iconIsCustomized: iconName != nil
            ),
            action: .default,
            displayText: name,
            items: []
        )
        watchConfig.items.append(folder)
    }

    /// Replace an item (or folder) in place, wherever it lives (root or inside a folder), preserving a
    /// folder's children. Used for name/icon edits — the caller passes a fully-built item so all other
    /// customization (colors, confirmation) and the action are preserved.
    func updateItem(_ item: MagicItem, at index: Int? = nil, inFolder folderId: String? = nil, info: MagicItem.Info?) {
        if let folderId {
            guard let folderIndex = folderIndex(withId: folderId),
                  var items = watchConfig.items[folderIndex].items,
                  let index = items.storedIndex(of: item, preferring: index) else { return }
            items[index] = item
            watchConfig.items[folderIndex].items = items
            seedInfo(info, for: item)
            return
        }
        if let index = watchConfig.items.storedIndex(of: item, preferring: index) {
            var updated = item
            if item.type == .folder {
                updated.items = watchConfig.items[index].items
            }
            watchConfig.items[index] = updated
            seedInfo(info, for: updated)
            return
        }
        for (folderIndex, folder) in watchConfig.items.enumerated() where folder.type == .folder {
            guard var items = folder.items,
                  let index = items.firstIndex(where: { $0.id == item.id && $0.serverId == item.serverId }) else { continue }
            items[index] = item
            var updatedFolder = folder
            updatedFolder.items = items
            watchConfig.items[folderIndex] = updatedFolder
            seedInfo(info, for: item)
            return
        }
    }

    func deleteItem(at offsets: IndexSet) {
        watchConfig.items.removeVisible(atOffsets: offsets, hidingServerIds: hiddenServerIds)
    }

    func moveItem(from source: IndexSet, to destination: Int) {
        watchConfig.items.moveVisible(
            fromOffsets: source,
            toOffset: destination,
            hidingServerIds: hiddenServerIds
        )
    }

    /// Move a root item one position up/down. Drag-to-reorder is unreliable on watchOS, so the edit
    /// UI drives reordering with explicit arrows.
    func moveItemUp(at index: Int) {
        moveItem(from: IndexSet(integer: index), to: index - 1)
    }

    func moveItemDown(at index: Int) {
        moveItem(from: IndexSet(integer: index), to: index + 2)
    }

    // MARK: Folder-scoped mutations

    func addItemToFolder(folderId: String, item: MagicItem, info: MagicItem.Info?) {
        guard let index = watchConfig.items.firstIndex(where: { $0.type == .folder && $0.id == folderId }) else { return }
        var folder = watchConfig.items[index]
        var items = folder.items ?? []
        items.append(item)
        folder.items = items
        watchConfig.items[index] = folder
        seedInfo(info, for: item)
    }

    func deleteItemInFolder(folderId: String, at offsets: IndexSet) {
        guard let index = watchConfig.items.firstIndex(where: { $0.type == .folder && $0.id == folderId }) else { return }
        var folder = watchConfig.items[index]
        var items = folder.items ?? []
        items.removeVisible(atOffsets: offsets, hidingServerIds: hiddenServerIds)
        folder.items = items
        watchConfig.items[index] = folder
    }

    func moveItemWithinFolder(folderId: String, from source: IndexSet, to destination: Int) {
        guard let index = watchConfig.items.firstIndex(where: { $0.type == .folder && $0.id == folderId }) else { return }
        var folder = watchConfig.items[index]
        var items = folder.items ?? []
        items.moveVisible(fromOffsets: source, toOffset: destination, hidingServerIds: hiddenServerIds)
        folder.items = items
        watchConfig.items[index] = folder
    }

    func moveItemUpInFolder(folderId: String, at index: Int) {
        moveItemWithinFolder(folderId: folderId, from: IndexSet(integer: index), to: index - 1)
    }

    func moveItemDownInFolder(folderId: String, at index: Int) {
        moveItemWithinFolder(folderId: folderId, from: IndexSet(integer: index), to: index + 2)
    }

    /// Remove an item (or folder) wherever it lives — the root or inside a folder.
    func removeItem(_ item: MagicItem, at index: Int? = nil, inFolder folderId: String? = nil) {
        if let folderId {
            guard let folderIndex = folderIndex(withId: folderId),
                  var items = watchConfig.items[folderIndex].items,
                  let index = items.storedIndex(of: item, preferring: index) else { return }
            items.remove(at: index)
            watchConfig.items[folderIndex].items = items
            return
        }
        if let index = watchConfig.items.storedIndex(of: item, preferring: index) {
            watchConfig.items.remove(at: index)
            return
        }
        for (folderIndex, folder) in watchConfig.items.enumerated() where folder.type == .folder {
            guard var items = folder.items,
                  let index = items.firstIndex(where: { $0.id == item.id && $0.serverId == item.serverId }) else { continue }
            items.remove(at: index)
            var updatedFolder = folder
            updatedFolder.items = items
            watchConfig.items[folderIndex] = updatedFolder
            return
        }
    }

    private func folderIndex(withId folderId: String) -> Int? {
        watchConfig.items.firstIndex(where: { $0.type == .folder && $0.id == folderId })
    }

    // MARK: Persistence

    /// Persist the working copy locally so offline edits survive, and — when the phone is reachable —
    /// push it to the phone (source of truth). Offline edits sync, or prompt on conflict, on the next
    /// reload.
    @MainActor
    func saveConfig() {
        watchConfig.stampModified()
        persistLocalConfig(watchConfig)
        guard isPhoneReachable else { return }
        isLoading = true
        pushLocalConfig(watchConfig)
    }

    private func persistLocalConfig(_ config: WatchConfig) {
        do {
            try Current.database().write { db in
                var config = config
                if config.id != WatchConfig.watchConfigId {
                    try WatchConfig.deleteAll(db)
                    config.id = WatchConfig.watchConfigId
                }
                try config.insert(db, onConflict: .replace)
            }
        } catch {
            Current.Log.error("Failed to persist watch config locally: \(error.localizedDescription)")
        }
    }

    // MARK: Conflict resolution

    struct ConfigConflict {
        let phoneConfig: WatchConfig?
        let phoneItemsInfo: [MagicItem.Info]
    }

    @MainActor
    func resolveConflictKeepingWatch() {
        let local = (try? WatchConfig.config()) ?? nil
        pendingConflict = nil
        isLoading = true
        pushLocalConfig(local)
    }

    @MainActor
    func resolveConflictUsingiPhone() {
        let conflict = pendingConflict
        pendingConflict = nil
        isLoading = true
        adopt(phoneConfig: conflict?.phoneConfig, itemsInfo: conflict?.phoneItemsInfo ?? [])
    }

    // MARK: Available items

    /// Serial queue the add flow's candidate build runs on. `loadInformation` and every info lookup
    /// below are synchronous database work, so on the main thread they froze the UI until the whole
    /// entity mirror had been resolved — which is exactly when the user is waiting for the picker to
    /// appear. Serial (not a global concurrent queue) so repeated appearances queue behind each other
    /// instead of contending for the same SQLite reader.
    private static let availableItemsQueue = DispatchQueue(label: "watch-available-items", qos: .userInitiated)

    /// Build the list of addable items (watch-supported domains across all servers) from the
    /// locally-mirrored database, so the add flow works without the phone nearby.
    ///
    /// The build runs off the main thread; `completion` is always delivered on the main queue. It can't
    /// fail: it reads the local mirror, and anything it can't resolve simply yields no candidates for
    /// that server, which the add flow shows as its empty state.
    func fetchAvailableItems(completion: @escaping (WatchConfigAvailableItems) -> Void) {
        Self.availableItemsQueue.async {
            Self.buildAvailableItems { items in
                DispatchQueue.main.async {
                    completion(items)
                }
            }
        }
    }

    /// Resolves every watch-supported entity across all servers into an addable candidate. Mirrors the
    /// phone-side picker's domain filter; items are stored as `type: .entity`. Synchronous database
    /// work throughout — call it on `availableItemsQueue`, never on the main thread.
    private static func buildAvailableItems(completion: @escaping (WatchConfigAvailableItems) -> Void) {
        let allowedDomains = Set(Domain.watchAddable.map(\.rawValue))
        let magicItemProvider = Current.magicItemProvider()
        magicItemProvider.loadInformation { entitiesPerServer in
            let groups: [WatchConfigAvailableItems.ServerGroup] = Current.servers.shownOnWatch.map { server in
                let serverId = server.identifier.rawValue
                let serverPrefix = "\(server.info.name)\(EntityContextSubtitle.separator)"
                let excluded = HAAppEntity.watchExcludedEntityIds(serverId: serverId)
                let candidates: [WatchConfigAvailableItems.Candidate] = (entitiesPerServer[serverId] ?? [])
                    .filter { $0.isWatchCompatible(allowedDomains: allowedDomains, excludedEntityIds: excluded) }
                    .compactMap { entity in
                        let item = MagicItem(id: entity.entityId, serverId: serverId, type: .entity)
                        guard let info = magicItemProvider.getInfo(for: item) else { return nil }
                        let context = info.contextSubtitle.map { subtitle in
                            subtitle.hasPrefix(serverPrefix) ? String(subtitle.dropFirst(serverPrefix.count)) : subtitle
                        }
                        return .init(
                            item: item,
                            info: info,
                            contextSubtitle: context,
                            areaName: magicItemProvider.getAreaName(for: item)
                        )
                    }
                return .init(serverId: serverId, serverName: server.info.name, candidates: candidates)
            }
            completion(WatchConfigAvailableItems(servers: groups))
        }
    }

    // MARK: Available areas

    /// Serial queue the add flow's area build runs on — `fetchWatchPopulatedAreas` is synchronous
    /// database work, same reasoning as `availableItemsQueue`.
    private static let availableAreasQueue = DispatchQueue(label: "watch-available-areas", qos: .userInitiated)

    /// Build the list of addable areas per server from the locally-mirrored database. Servers whose
    /// areas hold no watch-compatible entity are omitted entirely, so the flow never offers a dead
    /// entry. `completion` is always delivered on the main queue.
    func fetchAvailableAreas(completion: @escaping ([WatchAddableAreaGroup]) -> Void) {
        Self.availableAreasQueue.async {
            let groups = WatchAddableAreaGroup.make(servers: Current.servers.shownOnWatch)
            DispatchQueue.main.async {
                completion(groups)
            }
        }
    }

    /// Rows read an item's customization from its cached info, which the phone only rebuilds on its
    /// next sync, so the info takes the edited item's customization for an edit made offline to show.
    private func seedInfo(_ info: MagicItem.Info?, for item: MagicItem) {
        guard let info = info?.replacingCustomization(item.customization) else { return }
        if let index = magicItemsInfo.firstIndex(where: { $0.id == info.id }) {
            magicItemsInfo[index] = info
        } else {
            magicItemsInfo.append(info)
        }
    }
}
