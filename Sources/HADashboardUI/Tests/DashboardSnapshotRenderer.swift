import SwiftUI
import UIKit

/// Draws a view the way it looks once it has read what it shows.
///
/// The image strategies of SnapshotTesting draw a view as soon as it is laid out, before any of
/// its `.task`s has run. Here the view is put in a window of its own, given the time to settle
/// (until no spinner is left, or ten seconds), sized to fit its width where no height is given,
/// and only then drawn, layer by layer, as the strategies would.
@MainActor
enum DashboardSnapshotRenderer {
    /// An iPhone 17 Pro's screen, in points.
    static let phone = CGSize(width: 402, height: 874)

    /// The width of a card in a section on that phone, between the view's margins.
    static let cardWidth: CGFloat = 370

    /// Two pixels a point: enough to read the references, at half the size of the device's three.
    static let scale: CGFloat = 2

    /// - Parameter height: the window's height; `nil` for as tall as the view is at `width`.
    static func image(
        of view: some View,
        style: UIUserInterfaceStyle,
        width: CGFloat,
        height: CGFloat? = nil
    ) async -> UIImage {
        let controller = UIHostingController(rootView: view)
        if height == nil, #available(iOS 16.4, *) {
            // A card is drawn on its own, not under the screen's status bar.
            controller.safeAreaRegions = []
        }
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: width, height: height ?? phone.height))
        window.overrideUserInterfaceStyle = style
        window.rootViewController = controller
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        let deadline = Date().addingTimeInterval(10)
        repeat {
            try? await Task.sleep(for: .milliseconds(100))
            window.layoutIfNeeded()
        } while isLoading(window) && Date() < deadline
        if height == nil {
            let fitting = controller.sizeThatFits(in: CGSize(width: width, height: .greatestFiniteMagnitude))
            window.frame = CGRect(x: 0, y: 0, width: width, height: max(1, ceil(fitting.height)))
            controller.view.frame = window.bounds
        }
        // What the last answer changed, drawn and settled.
        try? await Task.sleep(for: .milliseconds(400))
        window.layoutIfNeeded()

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        return UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { context in
            window.layer.render(in: context.cgContext)
        }
    }

    /// Whether a spinner is still turning somewhere in the window.
    private static func isLoading(_ view: UIView) -> Bool {
        if let spinner = view as? UIActivityIndicatorView, spinner.isAnimating, !spinner.isHidden {
            return true
        }
        return view.subviews.contains { isLoading($0) }
    }
}
