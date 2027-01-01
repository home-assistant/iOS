import SwiftUI
import UIKit

/// Keeps the safe area out of the scroll view a paged `TabView` turns its pages in. Put it behind
/// each page.
///
/// The pages take the whole screen and are given the room of the bars themselves. The scroll view
/// can still be handed the safe area by the system, and then stops where that puts a page: half of
/// a bar at the side too far, or the bar's height too low.
struct NativeDashboardPagerSafeArea: UIViewRepresentable {
    func makeUIView(context: Context) -> Probe {
        Probe()
    }

    func updateUIView(_ view: Probe, context: Context) {}

    /// Finds the scroll view it is in, once it is in one.
    final class Probe: UIView {
        override func didMoveToWindow() {
            super.didMoveToWindow()
            guard window != nil, let pager = pager(), pager.contentInsetAdjustmentBehavior != .never else {
                return
            }
            pager.contentInsetAdjustmentBehavior = .never
            // What it was handed until now may have moved it. Only now: later, it may be turning a page.
            if pager.bounds.width > 0 {
                pager.contentOffset = Self.alignedOffset(for: pager.contentOffset, pageWidth: pager.bounds.width)
            }
        }

        private func pager() -> UIScrollView? {
            var ancestor = superview
            while let view = ancestor {
                if let scrollView = view as? UIScrollView, scrollView.isPagingEnabled {
                    return scrollView
                }
                ancestor = view.superview
            }
            return nil
        }

        /// Where the page nearest to an offset starts.
        static func alignedOffset(for offset: CGPoint, pageWidth: CGFloat) -> CGPoint {
            CGPoint(x: (offset.x / pageWidth).rounded() * pageWidth, y: .zero)
        }
    }
}

#Preview {
    TabView {
        Color.haPrimary
            .background(NativeDashboardPagerSafeArea())
    }
    .tabViewStyle(.page(indexDisplayMode: .never))
    .ignoresSafeArea()
}
