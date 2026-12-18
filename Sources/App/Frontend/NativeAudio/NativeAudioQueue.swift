import Foundation

/// A provider's logical queue. No player items, network requests or audio data are created here.
struct NativeAudioQueue {
    private(set) var items: [NativeAudioQueueItem]
    private(set) var currentID: String?
    private(set) var revision = 1

    var currentItem: NativeAudioQueueItem? {
        currentIndex.map { items[$0] }
    }

    var nextItem: NativeAudioQueueItem? {
        guard let index = currentIndex, items.indices.contains(index + 1) else { return nil }
        return items[index + 1]
    }

    var hasPrevious: Bool { (currentIndex ?? 0) > 0 }

    private var currentIndex: Int? {
        guard let currentID else { return nil }
        return items.firstIndex { $0.id == currentID }
    }

    init(items: [NativeAudioQueueItem], startID: String? = nil) throws {
        try Self.validate(items)
        if let startID, !items.contains(where: { $0.id == startID }) {
            throw NativeAudioQueueError.itemNotFound
        }
        self.items = items
        self.currentID = startID ?? items.first?.id
    }

    mutating func append(_ additions: [NativeAudioQueueItem], expectedRevision: Int) throws {
        try checkRevision(expectedRevision)
        try Self.validate(additions)
        guard Set(items.map(\.id)).isDisjoint(with: additions.map(\.id)) else {
            throw NativeAudioQueueError.invalidQueue
        }
        guard !additions.isEmpty else { return }
        if items.isEmpty {
            currentID = additions.first?.id
        }
        items.append(contentsOf: additions)
        revision += 1
    }

    mutating func remove(ids: [String], expectedRevision: Int) throws {
        try checkRevision(expectedRevision)
        let removed = Set(ids)
        guard removed.count == ids.count, removed.isSubset(of: Set(items.map(\.id))) else {
            throw NativeAudioQueueError.itemNotFound
        }
        guard !ids.isEmpty else { return }
        if let index = currentIndex, removed.contains(items[index].id) {
            currentID = items.dropFirst(index + 1).first { !removed.contains($0.id) }?.id
        }
        items.removeAll { removed.contains($0.id) }
        revision += 1
    }

    mutating func reorder(ids: [String], expectedRevision: Int) throws {
        try checkRevision(expectedRevision)
        guard ids.count == items.count, Set(ids) == Set(items.map(\.id)) else {
            throw NativeAudioQueueError.invalidQueue
        }
        guard ids != items.map(\.id) else { return }
        let byID = Dictionary(uniqueKeysWithValues: items.map { ($0.id, $0) })
        // The exact ID set was checked above; do not silently drop a missing item.
        items = try ids.map { id in
            guard let item = byID[id] else { throw NativeAudioQueueError.itemNotFound }
            return item
        }
        revision += 1
    }

    mutating func updateResource(
        id: String,
        resource: NativeAudioQueueItem.Resource,
        expectedRevision: Int
    ) throws {
        try checkRevision(expectedRevision)
        try resource.validate()
        guard let index = items.firstIndex(where: { $0.id == id }) else {
            throw NativeAudioQueueError.itemNotFound
        }
        guard items[index].resource != resource else { return }
        items[index].resource = resource
        revision += 1
    }

    mutating func replace(_ item: NativeAudioQueueItem, expectedRevision: Int) throws {
        try checkRevision(expectedRevision)
        try item.validate()
        items = [item]
        currentID = item.id
        revision += 1
    }

    mutating func clear(expectedRevision: Int) throws {
        try checkRevision(expectedRevision)
        guard !items.isEmpty else { return }
        items.removeAll()
        currentID = nil
        revision += 1
    }

    mutating func select(id: String) throws {
        guard items.contains(where: { $0.id == id }) else {
            throw NativeAudioQueueError.itemNotFound
        }
        currentID = id
    }

    @discardableResult
    mutating func advance() -> Bool {
        guard let index = currentIndex, items.indices.contains(index + 1) else {
            return false
        }
        currentID = items[index + 1].id
        return true
    }

    @discardableResult
    mutating func previous() -> Bool {
        guard let index = currentIndex, index > 0 else {
            return false
        }
        currentID = items[index - 1].id
        return true
    }

    private func checkRevision(_ expectedRevision: Int) throws {
        guard expectedRevision == revision else {
            throw NativeAudioQueueError.staleQueue
        }
    }

    private static func validate(_ items: [NativeAudioQueueItem]) throws {
        guard Set(items.map(\.id)).count == items.count else {
            throw NativeAudioQueueError.invalidQueue
        }
        try items.forEach { try $0.validate() }
    }
}
