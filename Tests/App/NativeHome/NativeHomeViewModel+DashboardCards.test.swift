import Foundation
import HADashboardKit
import HADashboardRuntimeKit
@testable import HADashboardUIKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// A long press on a dashboard's card: who is offered the editor, whose cards can be dragged to each
/// other's places, and what the server is told when one is.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardCardsTests {
    /// What the server stores for the dashboard, which a save replaces.
    @MainActor
    private final class Stored {
        nonisolated(unsafe) var configuration: [String: Any] = [
            "views": [
                ["path": "first", "cards": [Stored.tile("light.x"), Stored.tile("light.y")]],
                ["path": "second", "cards": [Stored.tile("light.a"), Stored.tile("light.b"), Stored.tile("light.c")]],
            ],
        ]
        nonisolated(unsafe) var refusesSaves = false

        nonisolated static func tile(_ entityId: String) -> [String: Any] {
            ["type": "tile", "entity": entityId]
        }

        /// The entities of a view's cards, in their order.
        func entities(ofView index: Int) -> [String] {
            let views = configuration["views"] as? [[String: Any]]
            let cards = views?[index]["cards"] as? [[String: Any]]
            return (cards ?? []).compactMap { $0["entity"] as? String }
        }
    }

    @MainActor
    private struct Fixture {
        let viewModel: NativeHomeViewModel
        let stub: NativeHomeStubServer
        let stored: Stored

        /// The entities of the cards of a view as it is drawn, in their order.
        func drawn(_ viewPath: String, of urlPath: String = "rooms") -> [String?] {
            let cards = viewModel.userView(urlPath: urlPath, viewPath: viewPath)?.cards ?? []
            return cards.map { $0.raw["entity"]?.stringValue }
        }
    }

    private func makeFixture(isAdmin: Bool = true) async -> Fixture {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stored = Stored()
        let stub = NativeHomeStubServer.install(reply: { request in
            // The server has no dashboard by that name: the overview is the one with no address.
            guard request.data["url_path"] as? String != "lovelace" else {
                return nil
            }
            switch request.type.command {
            case "lovelace/config":
                return HAData(value: stored.configuration)
            case "lovelace/config/save":
                guard !stored.refusesSaves, let config = request.data["config"] as? [String: Any] else {
                    return nil
                }
                stored.configuration = config
                return HAData(value: [:])
            default:
                return home(request)
            }
        })
        let viewModel = await stub.loadedViewModel()
        await viewModel.loadDashboard(urlPath: "rooms")
        return Fixture(viewModel: viewModel, stub: stub, stored: stored)
    }

    /// Drags the first card of a view onto another of its cards.
    private func dragFirstCard(ofView index: Int, onto card: Int, with mover: DashboardCardMover) {
        let payload = mover.payload(for: ["views", .index(index), "cards", 0])
        #expect(mover.drop([payload], on: ["views", .index(index), "cards", .index(card)]))
    }

    /// Waits until something is so, and fails the test when it is not in time.
    private func wait(until isSo: () -> Bool, _ what: Comment) async throws {
        for _ in 0 ..< 1000 where !isSo() {
            try await Task.sleep(for: .milliseconds(10))
        }
        try #require(isSo(), what)
    }

    @Test func aDraggedCardTakesThePlaceItIsDroppedOn() async throws {
        let fixture = await makeFixture()
        let mover = try #require(fixture.viewModel.cardMover(urlPath: "rooms", viewId: "second"))
        let moved = ["light.b", "light.c", "light.a"]

        dragFirstCard(ofView: 1, onto: 2, with: mover)

        try await wait(until: { fixture.drawn("second") == moved }, "The dashboard is drawn as it was saved")
        #expect(fixture.stored.entities(ofView: 1) == moved)
    }

    @Test func aMoveTheServerRefusesIsFeltAndTheDashboardIsReadAgain() async throws {
        let fixture = await makeFixture()
        let stored = fixture.stored
        var isFelt = false
        fixture.viewModel.context.feedback = { feedback in
            guard feedback == .failure else { return }
            isFelt = true
            // Changed elsewhere in the meantime, so only a dashboard that is read again shows it.
            stored.configuration = [
                "views": [
                    ["path": "first", "cards": [Stored.tile("light.x")]],
                    ["path": "second", "cards": [Stored.tile("light.c"), Stored.tile("light.d")]],
                ],
            ]
        }
        stored.refusesSaves = true
        let mover = try #require(fixture.viewModel.cardMover(urlPath: "rooms", viewId: "second"))

        dragFirstCard(ofView: 1, onto: 2, with: mover)

        try await wait(until: { isFelt }, "The refused move is felt")
        try await wait(until: { fixture.drawn("second") == ["light.c", "light.d"] }, "The dashboard is read again")
        #expect(fixture.stub.sent("lovelace/config/save").count == 1)
    }

    @Test func aCardOfTheOverviewIsMovedToo() async throws {
        let fixture = await makeFixture()
        await fixture.viewModel.loadDashboard(urlPath: "lovelace")
        let mover = try #require(fixture.viewModel.cardMover(urlPath: "lovelace", viewId: "second"))
        let moved = ["light.b", "light.c", "light.a"]

        dragFirstCard(ofView: 1, onto: 2, with: mover)

        try await wait(until: { fixture.drawn("second", of: "lovelace") == moved }, "The overview is drawn as saved")
        #expect(fixture.stored.entities(ofView: 1) == moved)
    }

    @Test func aCardOfAnotherServersDashboardIsNotTaken() async throws {
        let homeModel = await makeFixture().viewModel
        let cabinModel = await makeFixture().viewModel
        let home = try #require(homeModel.cardMover(urlPath: "rooms", viewId: "second"))
        let cabin = try #require(cabinModel.cardMover(urlPath: "rooms", viewId: "second"))
        let payload = home.payload(for: ["views", 1, "cards", 0])

        #expect(!cabin.drop([payload], on: ["views", 1, "cards", 2]))
    }

    /// The two cards are dragged in one window, or each in a window of its own.
    @Test(arguments: [1, 2])
    func aCardMovedWhileAnotherIsBeingSavedDoesNotUndoIt(windows: Int) async throws {
        let fixture = await makeFixture()
        var other = fixture
        if windows == 2 {
            other = await Fixture(viewModel: fixture.stub.loadedViewModel(), stub: fixture.stub, stored: fixture.stored)
            await other.viewModel.loadDashboard(urlPath: "rooms")
        }
        let second = try #require(fixture.viewModel.cardMover(urlPath: "rooms", viewId: "second"))
        let first = try #require(other.viewModel.cardMover(urlPath: "rooms", viewId: "first"))
        fixture.stub.connection.hold("lovelace/config/save")
        defer { fixture.stub.connection.release() }

        dragFirstCard(ofView: 1, onto: 2, with: second)
        dragFirstCard(ofView: 0, onto: 1, with: first)

        try await wait(until: { !fixture.stub.sent("lovelace/config/save").isEmpty }, "The first move is saved")
        // Long enough for the other move to be sent too, if it did not wait.
        try await Task.sleep(for: .milliseconds(200))
        #expect(fixture.stub.sent("lovelace/config/save").count == 1)
        fixture.stub.connection.release()

        try await wait(until: { other.drawn("first") == ["light.y", "light.x"] }, "The other move is drawn")
        #expect(fixture.stored.entities(ofView: 0) == ["light.y", "light.x"])
        #expect(fixture.stored.entities(ofView: 1) == ["light.b", "light.c", "light.a"])
        #expect(fixture.drawn("second") == ["light.b", "light.c", "light.a"])
    }

    @Test func onlyWhoMayEditADashboardMovesItsCards() async {
        let admin = await makeFixture().viewModel
        #expect(admin.cardMover(urlPath: "rooms", viewId: "gone") == nil)
        #expect(admin.cardMover(urlPath: "unread", viewId: "second") == nil)
        #expect(admin.editEntry(urlPath: "unread", viewId: "second", viewPath: nil) == nil)

        let user = await makeFixture(isAdmin: false).viewModel
        #expect(user.userView(urlPath: "rooms", viewPath: "second") != nil)
        #expect(user.cardMover(urlPath: "rooms", viewId: "second") == nil)
        #expect(user.editEntry(urlPath: "rooms", viewId: "second", viewPath: "second") == nil)
        #expect(user.editEntry(forViewPath: NativeHomePath.overview) == nil)
    }

    @Test func aCardsMenuOpensTheEditorOnItsView() async throws {
        let viewModel = await makeFixture().viewModel
        let entry = try #require(viewModel.editEntry(urlPath: "rooms", viewId: "second", viewPath: "second"))
        #expect(entry.title == FrontendStrings.uiPanelLovelaceMenuConfigureUi)

        entry()

        #expect(
            viewModel.router.editedDashboard
                == NativeHomeEditedDashboard(urlPath: "rooms", viewIndex: 1, viewId: "second", viewPath: "second")
        )
    }

    @Test func aCardsMenuOnTheHomeOpensTheHomesEditor() async throws {
        let viewModel = await makeFixture().viewModel
        let entry = try #require(viewModel.editEntry(forViewPath: NativeHomePath.overview))
        #expect(entry.title == viewModel.editTitle(forViewPath: NativeHomePath.overview))

        entry()

        #expect(viewModel.router.isEditingHome)
        #expect(viewModel.editEntry(forViewPath: "no-editor") == nil)
    }
}
