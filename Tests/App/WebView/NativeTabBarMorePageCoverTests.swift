@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// App Labs: a page opened from the More tab's list covers the whole screen, and goes when it is
/// closed or another tab is chosen.
@MainActor
@Suite(.sharedState)
struct NativeTabBarMorePageCoverTests {
    @available(iOS 26, *)
    @Test("A page from the More list opens over the screen, closes, opens again and goes for a tab")
    func thePageFollowsTheList() async throws {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarMorePageCoverTests.cover")
        let page = try #require(viewModel.moreItems.first { $0.sidebarItem != nil })
        let tab = try #require(viewModel.regularTabItems.first)
        let controller = UIHostingController(rootView: Color.clear.modifier(
            NativeTabBarMorePageCover(viewModel: viewModel, isNativeHome: true)
        ))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            controller.dismiss(animated: false)
            window.isHidden = true
            window.rootViewController = nil
        }
        controller.view.layoutIfNeeded()
        let isPresented = { controller.presentedViewController != nil }

        viewModel.open(page)
        try await settle(window, until: isPresented)
        #expect(isPresented())

        viewModel.closeMorePage()
        try await settle(window, until: { !isPresented() })
        #expect(!isPresented())
        #expect(viewModel.selection == .more)

        viewModel.open(page)
        try await settle(window, until: isPresented)
        #expect(isPresented())

        viewModel.didSelect(tab.tab)
        try await settle(window, until: { !isPresented() })
        #expect(!isPresented())
        #expect(!viewModel.isShowingMorePage)
    }

    @available(iOS 26, *)
    @Test("With the native home off nothing covers the list: the frontend shows the page")
    func nothingCoversTheListWithoutTheNativeHome() async throws {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarMorePageCoverTests.off")
        let page = try #require(viewModel.moreItems.first { $0.sidebarItem != nil })
        let controller = UIHostingController(rootView: Color.clear.modifier(
            NativeTabBarMorePageCover(viewModel: viewModel, isNativeHome: false)
        ))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        window.rootViewController = controller
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        viewModel.open(page)
        try await settle(window, until: { _ in false })

        #expect(viewModel.isShowingMorePage)
        #expect(controller.presentedViewController == nil)
    }

    @available(iOS 26, *)
    @Test("The page carries the button that closes it")
    func thePageHasItsCloseButton() throws {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarMorePageCoverTests.snapshot")
        let page = try #require(viewModel.moreItems.first { $0.sidebarItem != nil })
        viewModel.open(page)

        assertLightDarkSnapshots(of: NativeTabBarMorePage(viewModel: viewModel))
    }

    /// The cover comes and goes with an animation, so the window is given a moment to catch up.
    private func settle(_ window: UIWindow, until condition: () -> Bool) async throws {
        for _ in 0 ..< 100 where !condition() {
            try await Task.sleep(for: .milliseconds(20))
            window.rootViewController?.view.layoutIfNeeded()
        }
    }

    private func settle(_ window: UIWindow, until condition: (UIWindow) -> Bool) async throws {
        try await settle(window, until: { condition(window) })
    }
}
