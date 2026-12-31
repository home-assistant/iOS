import Combine
import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// What the router's stacks hold as the app moves: views of the home pushed and popped, a view
/// asked for before there is a dashboard, the sheet an area opens in, and pages of the user's own
/// dashboards pushed over whatever the tap came from.
@MainActor
struct NativeHomeRouterStackTests {
    private struct Fixture {
        let router: NativeHomeRouter
        let dataSource: NativeHomeRouterDataSourceStub
        /// The pages the router asked its host to move to.
        let moves: () -> [String]
    }

    private func makeFixture(address: String? = "/home") -> Fixture {
        let router = NativeHomeRouter(context: DashboardContext())
        let dataSource = NativeHomeRouterDataSourceStub()
        router.dataSource = dataSource
        var moves: [String] = []
        router.onMove = { [weak router] address in
            moves.append(address)
            router?.didMove(to: address)
        }
        router.didMove(to: address)
        return Fixture(router: router, dataSource: dataSource, moves: { moves })
    }

    /// What the router does after an `await` of its own is done a turn or two later.
    private func settle() async {
        for _ in 0 ..< 5 {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    @Test func theUsersDashboardsScreensLeaveTheStackAndTheHomesStay() {
        let fixture = makeFixture()
        fixture.router.path = ["areas-kitchen", "/lovelace/rooms"]

        fixture.router.popDashboardRoutes()
        #expect(fixture.router.path == ["areas-kitchen"])

        // Nothing of a dashboard's on the stack: it is left as it is.
        fixture.router.popDashboardRoutes()
        #expect(fixture.router.path == ["areas-kitchen"])
    }

    /// Everything on every page is checked again when the router says it changed, which a swipe from
    /// one view of a dashboard to the next is felt by.
    @Test func goingToAnotherViewTellsNobodyThatSomethingChanged() {
        let fixture = makeFixture(address: "/lovelace/rooms")
        var changes = 0
        let observation = fixture.router.objectWillChange.sink { changes += 1 }
        defer { observation.cancel() }

        fixture.router.move(to: "/lovelace/lights")

        #expect(fixture.router.address == "/lovelace/lights")
        #expect(changes == 0)
    }

    @Test func aViewShownFromOutsideReplacesTheStack() {
        let fixture = makeFixture()

        fixture.router.show(viewPath: "areas-kitchen")
        #expect(fixture.router.path == ["areas-kitchen"])
        fixture.router.show(viewPath: "areas-kitchen")
        #expect(fixture.router.path == ["areas-kitchen"])

        fixture.router.show(viewPath: NativeHomePath.overview)
        #expect(fixture.router.path.isEmpty)
    }

    @Test func aViewAskedForBeforeThereIsADashboardIsShownOnceThereIsOne() {
        let fixture = makeFixture()
        fixture.dataSource.hasDashboard = false

        fixture.router.show(viewPath: "lights")
        #expect(fixture.router.path.isEmpty)

        fixture.dataSource.hasDashboard = true
        fixture.router.dashboardDidChange()
        #expect(fixture.router.path == ["lights"])
    }

    @Test func aViewThatIsGoneLeavesTheStackWhenTheHomeChanges() {
        let fixture = makeFixture()
        fixture.router.path = ["areas-garage", "/lovelace/rooms"]
        fixture.dataSource.knowsThePages = false

        fixture.router.dashboardDidChange()
        #expect(fixture.router.path == ["/lovelace/rooms"])

        // Without a data source there is nothing to check the stack against.
        fixture.router.dataSource = nil
        fixture.router.dashboardDidChange()
        #expect(fixture.router.path == ["/lovelace/rooms"])
    }

    @Test func aLinkToADashboardWithNothingToDrawIsSaid() async {
        let fixture = makeFixture()

        fixture.router.open(address: "/generated")
        await settle()
        #expect(fixture.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/generated"))
        #expect(fixture.moves().isEmpty)

        // Restoring it says nothing.
        fixture.router.unsupportedAction = nil
        fixture.router.restore(address: "/lovelace/nowhere")
        await settle()
        #expect(fixture.router.unsupportedAction == nil)
        #expect(fixture.moves().isEmpty)
    }

    @Test func insideAnAreasSheetTheOverviewClosesItAndAViewIsPushedInIt() async {
        let fixture = makeFixture()
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)

        fixture.router.navigate(to: "lights")
        #expect(fixture.router.sheetPath == ["lights"])
        fixture.router.navigate(to: "lights")
        #expect(fixture.router.sheetPath == ["lights"])

        // A view of a user's dashboard is pushed in the sheet too.
        fixture.router.openPage("/lovelace/garden")
        await settle()
        #expect(fixture.router.sheetPath == ["lights", "/lovelace/garden"])
        fixture.router.openPage("/lovelace/garden")
        await settle()
        #expect(fixture.router.sheetPath == ["lights", "/lovelace/garden"])

        fixture.router.navigate(to: NativeHomePath.overview)
        #expect(fixture.router.areaSheet == nil)
    }

    @Test func theScreensOfADeletedAreaAreLeft() {
        let fixture = makeFixture()
        fixture.router.path = ["lights", "areas-kitchen"]
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-garage", sourceID: nil)
        fixture.router.sheetPath = ["areas-kitchen"]

        fixture.router.leaveArea("kitchen")
        #expect(fixture.router.path == ["lights"])
        #expect(fixture.router.sheetPath.isEmpty)
        #expect(fixture.router.areaSheet?.route == "areas-garage")

        fixture.router.leaveArea("garage")
        #expect(fixture.router.areaSheet == nil)
    }

    @Test func onTheHomeTheOverviewEmptiesTheStack() {
        let fixture = makeFixture()
        fixture.router.path = ["lights"]

        fixture.router.navigate(to: NativeHomePath.overview)
        #expect(fixture.router.path.isEmpty)
    }

    @Test func onAnotherDashboardAViewIsPushedAndTheOverviewIsTheHomeTab() {
        let fixture = makeFixture(address: "/lovelace/rooms")

        fixture.router.navigate(to: "lights")
        #expect(fixture.router.path == ["lights"])

        fixture.router.navigate(to: NativeHomePath.overview)
        #expect(fixture.moves() == ["/home"])
    }
}
