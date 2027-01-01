@testable import HomeAssistant
import Testing
import UIKit

/// The scroll view the views of a dashboard are swiped in takes no safe area: with a bar at the side,
/// as on an open iPhone Duo, it would leave the page half of the bar off its place, and under the
/// bar's height.
@MainActor
struct NativeDashboardPagerSafeAreaTests {
    private func show(_ probe: UIView, in container: UIView) -> UIWindow {
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 466, height: 678))
        container.frame = window.bounds
        container.addSubview(probe)
        window.addSubview(container)
        return window
    }

    @Test(arguments: [(CGPoint(x: 42, y: 0), 0.0), (CGPoint(x: 508, y: -82), 466.0)])
    func aPageTheSafeAreaMovedIsPutBack(offset: CGPoint, x: CGFloat) {
        let pager = UIScrollView()
        pager.isPagingEnabled = true
        pager.contentSize = CGSize(width: 466 * 3, height: 678)
        pager.frame = CGRect(x: 0, y: 0, width: 466, height: 678)
        pager.contentOffset = offset

        let window = show(NativeDashboardPagerSafeArea.Probe(), in: pager)

        #expect(window.subviews.contains(pager))
        #expect(pager.contentInsetAdjustmentBehavior == .never)
        #expect(pager.contentOffset == CGPoint(x: x, y: 0))
    }

    /// The system's own choice is a background behind the bar for as long as the spinner is in it.
    @available(iOS 26.0, *)
    @Test func theBarHasNoBackgroundWhileItsSpinnerTurns() {
        let pager = UIScrollView()
        pager.isPagingEnabled = true
        let probe = NativeDashboardPagerSafeArea.Probe()
        probe.isWaiting = true

        let window = show(probe, in: pager)
        #expect(window.subviews.contains(pager))
        #expect(pager.topEdgeEffect.style == .soft)

        probe.isWaiting = false
        #expect(pager.topEdgeEffect.style == .automatic)

        probe.isWaiting = true
        #expect(pager.topEdgeEffect.style == .soft)
    }

    @Test func aScrollViewThatDoesNotPageIsLeftAlone() {
        let scrollView = UIScrollView()
        scrollView.contentSize = CGSize(width: 466, height: 2000)
        scrollView.contentOffset = CGPoint(x: 0, y: 42)

        let window = show(NativeDashboardPagerSafeArea.Probe(), in: scrollView)

        #expect(window.subviews.contains(scrollView))
        #expect(scrollView.contentInsetAdjustmentBehavior == .automatic)
        #expect(scrollView.contentOffset == CGPoint(x: 0, y: 42))
    }
}
