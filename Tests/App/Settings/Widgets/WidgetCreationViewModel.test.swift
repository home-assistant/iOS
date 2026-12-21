import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Building a custom widget: its items are added, edited, reordered and removed, and Save refuses a
/// widget without a name or items, stores a complete one, and reports a database failure.
/// Shared state: swaps `Current.database` and `Current.magicItemProvider`; saving reloads widgets.
@Suite(.sharedState)
struct WidgetCreationViewModelTests {
    private let kitchen = MagicItem(id: "light.kitchen", serverId: "1", type: .entity)
    private let porch = MagicItem(id: "light.porch", serverId: "1", type: .entity)
    private let pump = MagicItem(id: "switch.pump", serverId: "1", type: .entity)

    @Test func itemsAreAddedEditedMovedAndRemoved() {
        let viewModel = WidgetCreationViewModel(widget: CustomWidget(id: "w", name: "Widget", items: []))
        viewModel.addItem(kitchen)
        viewModel.addItem(porch)
        viewModel.addItem(pump)

        var renamed = porch
        renamed.displayText = "Porch"
        viewModel.updateItem(renamed, at: 1)
        #expect(viewModel.widget.items[1].displayText == "Porch")
        viewModel.updateItem(MagicItem(id: "unknown", serverId: "1", type: .entity), at: 1)
        viewModel.updateItem(renamed, at: 3)
        #expect(viewModel.widget.items.map(\.id) == ["light.kitchen", "light.porch", "switch.pump"])

        viewModel.moveItem(from: IndexSet(integer: 0), to: 3)
        #expect(viewModel.widget.items.map(\.id) == ["light.porch", "switch.pump", "light.kitchen"])
        viewModel.deleteItem(at: IndexSet(integer: 0))
        viewModel.deleteItem(at: IndexSet(integer: 0))
        #expect(viewModel.widget.items.map(\.id) == ["light.kitchen"])
    }

    @Test func itemsForTheSameEntityAreEditedAndRemovedIndependently() {
        let lock = MagicItem(id: "lock.front_door", serverId: "1", type: .entity)
        let viewModel = WidgetCreationViewModel(widget: CustomWidget(id: "w", name: "Widget", items: []))
        viewModel.addItem(lock)
        viewModel.addItem(lock)
        viewModel.addItem(lock)
        #expect(viewModel.widget.itemKeys == ["1-lock.front_door", "1-lock.front_door#2", "1-lock.front_door#3"])

        var unlock = lock
        unlock.displayText = "Unlock"
        unlock.action = .turnOff
        viewModel.updateItem(unlock, at: 1)
        var locking = lock
        locking.displayText = "Lock"
        locking.action = .turnOn
        viewModel.updateItem(locking, at: 2)

        #expect(viewModel.widget.items.map(\.displayText) == [nil, "Unlock", "Lock"])
        #expect(viewModel.widget.items.map { $0.action?.id } == ["default", "turnOff", "turnOn"])

        viewModel.deleteItem(at: IndexSet(integer: 1))
        #expect(viewModel.widget.items.map(\.displayText) == [nil, "Lock"])
        #expect(viewModel.widget.itemKeys == ["1-lock.front_door", "1-lock.front_door#2"])
    }

    @Test func saveNeedsANameAndItemsThenStoresTheWidget() throws {
        let previousDatabase = Current.database
        let previousProvider = Current.magicItemProvider
        defer {
            Current.database = previousDatabase
            Current.magicItemProvider = previousProvider
        }
        let database = try SettingsTestDatabase.make()
        Current.database = { database }
        Current.magicItemProvider = { SilentMagicItemProvider() }

        let viewModel = WidgetCreationViewModel(widget: CustomWidget(
            id: "w",
            name: "  ",
            items: [kitchen],
            itemsStates: [kitchen.serverUniqueId: .pendingConfirmation]
        ))
        viewModel.load()
        viewModel.save()
        #expect(viewModel.showError)
        #expect(!viewModel.shouldDismiss)

        viewModel.showError = false
        viewModel.widget.name = "Kitchen"
        viewModel.save()
        #expect(viewModel.shouldDismiss)
        let stored = try database.read { db in try CustomWidget.fetchAll(db) }
        #expect(stored.map(\.name) == ["Kitchen"])
        #expect(stored.first?.itemsStates.isEmpty == true)

        Current.database = { try! DatabaseQueue() }
        viewModel.shouldDismiss = false
        viewModel.save()
        #expect(viewModel.showError)
        #expect(!viewModel.shouldDismiss)
    }
}

private final class SilentMagicItemProvider: MagicItemProviderProtocol {
    func loadInformation(completion: @escaping ([String: [HAAppEntity]]) -> Void) {
        completion([:])
    }

    func loadInformation() async -> [String: [HAAppEntity]] {
        [:]
    }

    func getInfo(for item: MagicItem) -> MagicItem.Info? {
        nil
    }

    func getAreaName(for item: MagicItem) -> String? {
        nil
    }
}
