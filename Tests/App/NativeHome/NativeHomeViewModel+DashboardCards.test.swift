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
                ["path": "first", "cards": [Stored.tile("light.other")]],
                ["path": "second", "cards": [Stored.tile("light.a"), Stored.tile("light.b"), Stored.tile("light.c")]],
            ],
        ]
        nonisolated(unsafe) var refusesSaves = false

        nonisolated static func tile(_ entityId: String) -> [String: Any] {
            ["type": "tile", "entity": entityId]
        }

        /// The entities of the second view's cards, in their order.
        var entities: [String] {
            let views = configuration["views"] as? [[String: Any]]
            let cards = views?.last?["cards"] as? [[String: Any]]
            return (cards ?? []).compactMap { $0["entity"] as? String }
        }
    }

    private struct Fixture {
        let viewModel: NativeHomeViewModel
        let stub: NativeHomeStubServer
        let stored: Stored
    }

    private func makeFixture(isAdmin: Bool = true) async -> Fixture {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stored = Stored()
        let stub = NativeHomeStubServer.install(reply: { request in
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

    /// Drags the second view's first card onto its last, and waits for the dashboard to be read again.
    private func dragFirstCardToTheEnd(_ mover: DashboardCardMover, in fixture: Fixture) async throws {
        let read = fixture.stub.sent("lovelace/config").count
        let payload = mover.payload(for: ["views", 1, "cards", 0])
        #expect(mover.drop([payload], on: ["views", 1, "cards", 2]))
        // Once by the move, which looks at what is stored now, and once to draw it.
        for _ in 0 ..< 500 where fixture.stub.sent("lovelace/config").count < read + 2 {
            try await Task.sleep(for: .milliseconds(10))
        }
        await fixture.viewModel.loadDashboard(urlPath: "rooms")
    }

    @Test func aDraggedCardTakesThePlaceItIsDroppedOn() async throws {
        let fixture = await makeFixture()
        let mover = try #require(fixture.viewModel.cardMover(urlPath: "rooms", viewId: "second"))

        try await dragFirstCardToTheEnd(mover, in: fixture)

        #expect(fixture.stored.entities == ["light.b", "light.c", "light.a"])
        let drawn = fixture.viewModel.userView(urlPath: "rooms", viewPath: "second")?.cards ?? []
        #expect(drawn.map { $0.raw["entity"]?.stringValue } == ["light.b", "light.c", "light.a"])
    }

    @Test func aMoveTheServerRefusesIsFeltAndNothingMoves() async throws {
        let fixture = await makeFixture()
        var isFelt = false
        fixture.viewModel.context.feedback = { feedback in
            isFelt = isFelt || feedback == .failure
        }
        fixture.stored.refusesSaves = true
        let mover = try #require(fixture.viewModel.cardMover(urlPath: "rooms", viewId: "second"))

        try await dragFirstCardToTheEnd(mover, in: fixture)

        #expect(isFelt)
        #expect(fixture.stored.entities == ["light.a", "light.b", "light.c"])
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
