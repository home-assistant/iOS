#if os(iOS)
@testable import HADashboardUIKit
import SwiftUI
import Testing
import UIKit

/// While its server has yet to answer, a view fades what scrolls and not the scroll view: with an
/// effect around that one, the system draws the bar above it with a background.
@MainActor
struct DashboardWaitingScrollViewTests {
    @Test(arguments: [nil, "Connecting…"])
    func nothingAroundTheScrollViewIsFaded(statusMessage: String?) async throws {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 393, height: 852))
        window.rootViewController = UIHostingController(
            rootView: DashboardViewScreen(view: DashboardPreviewFixtures.overview)
                .environmentObject(DashboardPreviewFixtures.context)
                .environment(\.dashboardStatusMessage, statusMessage)
        )
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        let found = try await scrollView(in: window)
        let scrollView = try #require(found)
        let around = sequence(first: scrollView as UIView, next: \.superview)
        #expect(around.allSatisfy { $0.layer.opacity == 1 && ($0.layer.filters ?? []).isEmpty })
    }

    /// The scroll view of the page, once it has something to scroll.
    private func scrollView(in window: UIWindow) async throws -> UIScrollView? {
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
        return nil
    }

    private static func scrollViews(in view: UIView) -> [UIScrollView] {
        view.subviews.flatMap { [$0 as? UIScrollView].compactMap { $0 } + scrollViews(in: $0) }
    }
}
#endif
