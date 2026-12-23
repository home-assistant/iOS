import Foundation
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native sidebar reads what it lists again when the app itself changed it: the dashboards'
/// pages and the sidebar's editor tell it through the native home.
///
/// `.sharedState`: installs an API for its server in `Current`.
@Suite(.sharedState)
@MainActor
struct MacSidebarRefreshTests {
    private func withViewModel(
        _ body: (MacSidebarViewModel, HAMockConnection) async throws -> Void
    ) async throws {
        let previousCachedApis = Current.cachedApis
        defer { Current.cachedApis = previousCachedApis }
        let suiteName = "MacSidebarRefreshTests"
        let userDefaults = try #require(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        defer { userDefaults.removePersistentDomain(forName: suiteName) }

        let server = Server.fake()
        let api = HomeAssistantAPI(server: server)
        let connection = HAMockConnection()
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)

        let viewModel = MacSidebarViewModel(
            server: server,
            overlayState: WebFrontendOverlayState(),
            snapshotStore: MacSidebarSnapshotStore(userDefaults: userDefaults)
        )
        defer {
            viewModel.stop()
            // The requests are never answered; left pending they would keep the connection and view model alive.
            connection.pendingRequests.removeAll()
            connection.pendingSubscriptions.removeAll()
        }
        try await body(viewModel, connection)
    }

    private func userDataReads(_ connection: HAMockConnection) -> Int {
        connection.pendingRequests.filter { $0.request.type.command == "frontend/get_user_data" }.count
    }

    @Test func aSidebarThatIsFollowedReadsItsDataAgain() async throws {
        try await withViewModel { viewModel, connection in
            viewModel.start()
            let reads = userDataReads(connection)
            let subscriptions = connection.pendingSubscriptions.count
            #expect(reads > 0)

            viewModel.refresh()

            // The page that is opened on is asked for once more, and the rest is followed afresh.
            #expect(userDataReads(connection) > reads)
            #expect(connection.pendingSubscriptions.count >= subscriptions)
        }
    }

    @Test func aSidebarNobodyFollowsReadsNothing() async throws {
        try await withViewModel { viewModel, connection in
            viewModel.refresh()

            #expect(connection.pendingRequests.isEmpty)
            #expect(connection.pendingSubscriptions.isEmpty)
        }
    }

    /// The bar's native home tells the bar's sidebar.
    @Test func theNativeHomeTellsTheBarWhenTheSidebarChanged() {
        let bar = NativeTabBarNativeHomeFixture.viewModel(suiteName: "MacSidebarRefreshTests.bar")
        defer { UserDefaults(suiteName: "MacSidebarRefreshTests.bar")?
            .removePersistentDomain(forName: "MacSidebarRefreshTests.bar")
        }
        let nativeHome = bar.nativeHome

        #expect(nativeHome.onSidebarChanged != nil)
        // Nobody follows this sidebar: told, it reads nothing and nothing breaks.
        nativeHome.onSidebarChanged?()
        #expect(nativeHome.onSidebarChanged != nil)
    }
}
