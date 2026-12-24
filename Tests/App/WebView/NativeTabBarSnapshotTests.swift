@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing

@Suite(.sharedState)
@MainActor
struct NativeTabBarSnapshotTests {
    @available(iOS 26, *)
    @Test func moreView() {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarSnapshotTests.more")
        assertLightDarkSnapshots(
            of: NavigationStack { NativeTabBarMoreView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 26, *)
    @Test func moreViewWithMultipleServers() {
        let viewModel = NativeTabBarViewModel.preview(
            additionalServers: [ServerFixture.withRemoteConnection],
            suiteName: "NativeTabBarSnapshotTests.moreServers"
        )
        assertLightDarkSnapshots(
            of: NavigationStack { NativeTabBarMoreView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 26, *)
    @Test func moreViewInTheVerticalBar() {
        let viewModel = NativeTabBarViewModel.preview(
            additionalServers: [ServerFixture.withRemoteConnection],
            suiteName: "NativeTabBarSnapshotTests.moreVerticalBar"
        )
        assertLightDarkSnapshots(
            of: NavigationStack { NativeTabBarMoreView(viewModel: viewModel, usesVerticalBar: true) },
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 26, *)
    @Test func moreViewInTheVerticalBarShowingTheFrontend() throws {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarSnapshotTests.moreVerticalBarFrontend")
        viewModel.didSelect(.more)
        try viewModel.open(#require(viewModel.moreItems.first))
        assertLightDarkSnapshots(
            of: NavigationStack { NativeTabBarMoreView(viewModel: viewModel, usesVerticalBar: true) },
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 26, *)
    @Test func moreViewForANonAdmin() {
        let viewModel = NativeTabBarViewModel.preview(
            isAdmin: false,
            suiteName: "NativeTabBarSnapshotTests.moreNonAdmin"
        )
        assertLightDarkSnapshots(
            of: NavigationStack { NativeTabBarMoreView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    @Test func customizeView() {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarSnapshotTests.customize")
        assertLightDarkSnapshots(
            of: NavigationStack { NativeTabBarCustomizeView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    @Test func customizeViewWithHiddenPages() {
        let viewModel = NativeTabBarViewModel.preview(
            hiddenPanelPaths: ["logbook", "history"],
            suiteName: "NativeTabBarSnapshotTests.customizeHidden"
        )
        assertLightDarkSnapshots(
            of: NavigationStack { NativeTabBarCustomizeView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    @Test func customizeViewWhileEditing() {
        let viewModel = NativeTabBarViewModel.preview(
            hiddenPanelPaths: ["logbook"],
            suiteName: "NativeTabBarSnapshotTests.customizeEditing"
        )
        assertLightDarkSnapshots(
            of: NavigationStack { NativeTabBarCustomizeView(viewModel: viewModel, editMode: .active) },
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 26, *)
    @Test func tabBarWithMoreShowingTheFrontend() throws {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarSnapshotTests.tabBarMoreFrontend")
        viewModel.didSelect(.more)
        try viewModel.open(#require(viewModel.moreItems.first))
        assertLightDarkSnapshots(
            of: NativeTabBarContainerView(
                viewModel: viewModel,
                webViewController: nil,
                frontendOpacity: 1,
                frontendIgnoredSafeAreaEdges: .all,
                onNeedsWebViewController: {}
            ),
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 26, *)
    @Test func tabBarWithMoreSelected() {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarSnapshotTests.tabBarMore")
        viewModel.didSelect(.more)
        assertLightDarkSnapshots(
            of: NativeTabBarContainerView(
                viewModel: viewModel,
                webViewController: nil,
                frontendOpacity: 1,
                frontendIgnoredSafeAreaEdges: .all,
                onNeedsWebViewController: {}
            ),
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 26, *)
    @Test func tabBarTintedWithTheServersCapturedPrimaryColor() {
        let previousProvider = Current.frontendTheme
        defer { Current.frontendTheme = previousProvider }
        let stub = StubFrontendThemeProvider()
        stub.set(.purple, for: .primaryColor)
        Current.frontendTheme = { stub }

        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarSnapshotTests.tabBarTinted")
        viewModel.didSelect(.more)
        assertLightDarkSnapshots(
            of: NativeTabBarContainerView(
                viewModel: viewModel,
                webViewController: nil,
                frontendOpacity: 1,
                frontendIgnoredSafeAreaEdges: .all,
                onNeedsWebViewController: {}
            ),
            drawHierarchyInKeyWindow: true
        )
    }

    @available(iOS 26, *)
    @Test func moreViewTintedWithTheServersCapturedPrimaryColor() {
        let previousProvider = Current.frontendTheme
        defer { Current.frontendTheme = previousProvider }
        let stub = StubFrontendThemeProvider()
        stub.set(.purple, for: .primaryColor)
        Current.frontendTheme = { stub }

        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarSnapshotTests.moreTinted")
        assertLightDarkSnapshots(
            of: NavigationStack { NativeTabBarMoreView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }
}
