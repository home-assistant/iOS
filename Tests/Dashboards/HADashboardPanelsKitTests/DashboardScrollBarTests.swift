#if os(iOS)
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing
import UIKit

/// A dashboard scrolls without a bar at its side, wherever it is drawn.
@Suite(.serialized)
@MainActor
struct DashboardScrollBarTests {
    /// The scroll view of a page, the tallest of those that scroll down.
    private func scrollView(of page: some View) async throws -> UIScrollView {
        let window = UIWindow(frame: CGRect(origin: .zero, size: PanelSnapshotRenderer.phone))
        window.rootViewController = UIHostingController(rootView: page)
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        let deadline = Date().addingTimeInterval(30)
        while Date() < deadline {
            window.layoutIfNeeded()
            let found = Self.scrollViews(in: window)
                .filter { $0.contentSize.height > $0.bounds.height }
                .max { $0.bounds.height < $1.bounds.height }
            if let found {
                return found
            }
            try await Task.sleep(for: .milliseconds(50))
        }
        return try #require(nil as UIScrollView?)
    }

    private static func scrollViews(in view: UIView) -> [UIScrollView] {
        view.subviews.flatMap { [$0 as? UIScrollView].compactMap { $0 } + scrollViews(in: $0) }
    }

    @Test func aView() async throws {
        let page = DashboardViewScreen(view: DashboardPreviewFixtures.overview)
            .environmentObject(DashboardPreviewFixtures.context)
        let scrollView = try await scrollView(of: page)
        #expect(!scrollView.showsVerticalScrollIndicator)
    }

    @Test func aViewBeingEdited() async throws {
        let page = DashboardEditorViewContent(viewIndex: 0)
            .dashboardEditorPreview(DashboardEditorDemoFixtures.model())
        let scrollView = try await scrollView(of: page)
        #expect(!scrollView.showsVerticalScrollIndicator)
    }

    @Test func theEnergyDashboard() async throws {
        let page = DashboardEnergyPage(host: DashboardPanelsPreviewHost(), title: "Energy") {
            ToolbarItem(placement: .topBarTrailing) { EmptyView() }
        } menuItems: {
            ToolbarItem(placement: .topBarTrailing) { EmptyView() }
        }
        let scrollView = try await scrollView(of: page)
        #expect(!scrollView.showsVerticalScrollIndicator)
    }
}
#endif
