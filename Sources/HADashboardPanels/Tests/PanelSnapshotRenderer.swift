import SwiftUI
import UIKit

/// Draws a page the way it looks once it has read what it shows.
///
/// The image strategies of SnapshotTesting draw a view as soon as it is laid out, before any of
/// its `.task`s has run, which for these pages is a spinner. Here the page is put in a window of
/// its own, given the time to read the fixture host (until no spinner is left, or ten seconds),
/// and only then drawn, layer by layer, as the strategies would.
@MainActor
enum PanelSnapshotRenderer {
    /// An iPhone 17 Pro's screen, in points.
    static let phone = CGSize(width: 402, height: 874)

    /// Two pixels a point: enough to read the references, at half the size of the device's three.
    static let scale: CGFloat = 2

    static func image(
        of view: some View,
        style: UIUserInterfaceStyle,
        size: CGSize = phone
    ) async -> UIImage {
        let controller = UIHostingController(rootView: view)
        let window = UIWindow(frame: CGRect(origin: .zero, size: size))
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
        // What the last answer changed, drawn and settled.
        try? await Task.sleep(for: .milliseconds(500))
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
