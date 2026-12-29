import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The editor of a user's dashboard: who may open it, on which view, and what is drawn once it
/// closes.
///
/// `.isolatedEnvironment`: each test installs a stub server of its own in its own `Current`.
@Suite(.isolatedEnvironment)
@MainActor
struct NativeHomeViewModelDashboardEditorHostTests {
    /// What the stub server stores for every dashboard, which a test changes as an editor would.
    @MainActor
    private final class Stored {
        nonisolated(unsafe) var views: [[String: Any]] = [
            ["path": "first", "title": "First", "cards": [[String: Any]]()],
            ["path": "hidden", "subview": true, "cards": [[String: Any]]()],
            ["title": "No path", "cards": [[String: Any]]()],
        ]
    }

    private func viewModel(
        isAdmin: Bool = true
    ) async -> (viewModel: NativeHomeViewModel, stub: NativeHomeStubServer, stored: Stored) {
        let home = NativeHomeStubServer.homeReply(isAdmin: isAdmin)
        let stored = Stored()
        let stub = NativeHomeStubServer.install(reply: { request in
            switch request.type.command {
            case "lovelace/config": HAData(value: ["title": NSNull(), "views": stored.views])
            case "lovelace/config/save": HAData(value: [:])
            default: home(request)
            }
        })
        let viewModel = await stub.loadedViewModel()
        await viewModel.loadDashboard(urlPath: "rooms")
        return (viewModel, stub, stored)
    }

    @Test func theEditorOpensOnTheViewThatIsShownByItsStoredPlace() async {
        let (viewModel, _, _) = await viewModel()

        // Subviews and views with no path count.
        viewModel.edit(urlPath: "rooms", viewId: "2", viewPath: "2")

        #expect(
            viewModel.router.editedDashboard
                == NativeHomeEditedDashboard(urlPath: "rooms", viewIndex: 2, viewId: "2", viewPath: "2")
        )
        #expect(viewModel.router.editedDashboard?.id == "rooms")

        viewModel.edit(urlPath: "rooms", viewId: "gone", viewPath: "gone")
        #expect(viewModel.router.editedDashboard?.viewIndex == 0)
    }

    @Test func onlyAnAdministratorEdits() async {
        let (viewModel, stub, _) = await viewModel(isAdmin: false)
        let before = stub.sent("lovelace/config").count

        viewModel.edit(urlPath: "rooms", viewId: "first", viewPath: "first")
        let raw = await viewModel.rawDashboardConfiguration(urlPath: "rooms")

        #expect(viewModel.router.editedDashboard == nil)
        #expect((try? raw.get()) == nil)
        #expect(stub.sent("lovelace/config").count == before)
    }

    @Test func theEditorReadsWhatIsStoredWithItsNulls() async throws {
        let (viewModel, _, _) = await viewModel()

        let raw = try await viewModel.rawDashboardConfiguration(urlPath: "rooms").get()

        #expect((raw as? [String: Any])?["title"] is NSNull)
    }

    @Test func whileItsEditorIsUpASaveDoesNotReadTheDashboardAgain() async throws {
        let (viewModel, stub, _) = await viewModel()
        viewModel.edit(urlPath: "rooms", viewId: "first", viewPath: "first")
        let before = stub.sent("lovelace/config").count

        _ = try await viewModel.dashboards(.saveDashboardConfig(urlPath: "rooms", config: ["views": []])).get()

        #expect(stub.sent("lovelace/config").count == before)
    }

    @Test func aClosedEditorLeavesWhatItSavedOnTheSameView() async throws {
        let (viewModel, _, stored) = await viewModel()
        var moves: [String] = []
        viewModel.router.onMove = { moves.append($0) }
        viewModel.router.address = "/rooms"
        viewModel.edit(urlPath: "rooms", viewId: "first", viewPath: "first")
        let edited = try #require(viewModel.router.editedDashboard)
        stored.views[0]["title"] = "Changed"

        await viewModel.finishEditing(edited, onViewAt: 0)

        #expect(viewModel.userView(urlPath: "rooms", viewPath: "first")?.title == "Changed")
        #expect(moves.isEmpty)
    }

    @Test func aRenamedViewIsGoneToByItsNewAddress() async throws {
        let (viewModel, _, stored) = await viewModel()
        var moves: [String] = []
        viewModel.router.onMove = { moves.append($0) }
        viewModel.router.address = "/rooms/first"
        viewModel.edit(urlPath: "rooms", viewId: "first", viewPath: "first")
        let edited = try #require(viewModel.router.editedDashboard)
        stored.views[0]["path"] = "renamed"

        await viewModel.finishEditing(edited, onViewAt: 0)
        #expect(moves == ["/rooms/renamed"])

        // Under a page opened from the editor, the page the app is on is left alone.
        viewModel.router.path = ["/config/lovelace/dashboards"]
        await viewModel.finishEditing(edited, onViewAt: 0)
        #expect(moves.count == 1)

        // A view that is not there leads nowhere.
        viewModel.router.path = []
        await viewModel.finishEditing(edited, onViewAt: 9)
        #expect(moves.count == 1)
    }

    /// A page left on a view that is gone shows the first, as the frontend does.
    @Test func aViewThatIsGoneGivesWayToTheFirst() async {
        let (viewModel, _, _) = await viewModel()

        #expect(viewModel.shownView(urlPath: "rooms", viewPath: "2")?.title == "No path")
        #expect(viewModel.shownView(urlPath: "rooms", viewPath: "gone")?.id == "first")
        #expect(viewModel.shownView(urlPath: "rooms", viewPath: nil)?.id == "first")
        #expect(viewModel.shownView(urlPath: "unread", viewPath: "first") == nil)
    }

    /// A pushed page keeps the address it was pushed with, which may name a view that is gone or no
    /// view at all: the view the editor was left on takes the place of that.
    @Test(arguments: ["gone", nil])
    func aPushedPageFollowsTheEditorWhateverItsAddress(viewPath: String?) async throws {
        let (viewModel, _, _) = await viewModel()
        viewModel.router.path = ["areas-kitchen", NativeHomePath.route(urlPath: "rooms", viewId: viewPath)]
        viewModel.edit(urlPath: "rooms", viewId: "first", viewPath: viewPath)
        let edited = try #require(viewModel.router.editedDashboard)

        await viewModel.finishEditing(edited, onViewAt: 2)

        #expect(viewModel.router.path == ["areas-kitchen", "/rooms/2"])
    }

    /// A dashboard with no views is edited too: that is how it gets its first.
    @Test func aDashboardWithNoViewsIsGivenItsFirst() async throws {
        let (viewModel, _, stored) = await viewModel()
        var moves: [String] = []
        viewModel.router.onMove = { moves.append($0) }
        viewModel.router.address = "/rooms"
        #expect(!viewModel.hasNoViews(urlPath: "rooms"))
        #expect(!viewModel.hasNoViews(urlPath: "unread"))
        stored.views = []
        await viewModel.loadDashboard(urlPath: "rooms")
        #expect(viewModel.hasNoViews(urlPath: "rooms"))

        viewModel.edit(urlPath: "rooms", viewId: nil, viewPath: nil)
        let edited = try #require(viewModel.router.editedDashboard)
        #expect(edited.viewIndex == 0)

        // Closed without adding any.
        await viewModel.finishEditing(edited, onViewAt: 0)
        #expect(moves.isEmpty)

        stored.views = [["path": "new", "cards": [[String: Any]]()]]
        await viewModel.finishEditing(edited, onViewAt: 0)
        #expect(!viewModel.hasNoViews(urlPath: "rooms"))
        #expect(moves == ["/rooms/new"])
    }

    /// Two changes in a row: the second read is not taken for the first, already under way.
    @Test func aChangeDuringAReadIsReadToo() async throws {
        let (viewModel, stub, _) = await viewModel()
        let before = stub.sent("lovelace/config").count
        stub.connection.hold("lovelace/config")
        let first = Task { await viewModel.loadDashboard(urlPath: "rooms") }
        for _ in 0 ..< 500 where stub.sent("lovelace/config").count == before {
            try await Task.sleep(for: .milliseconds(10))
        }
        try #require(stub.sent("lovelace/config").count == before + 1)

        // The answer comes once the main actor is free, which is when the second is waiting.
        Task { stub.connection.release() }
        await viewModel.rereadDashboard(urlPath: "rooms")
        await first.value

        #expect(stub.sent("lovelace/config").count == before + 2)
    }
}
