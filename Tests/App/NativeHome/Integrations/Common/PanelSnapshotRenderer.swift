import SwiftUI
import UIKit

/// Draws a page the way it looks once it has read what it shows.
///
/// The image strategies of SnapshotTesting draw a view as soon as it is laid out, before any of
/// its `.task`s has run, which for these pages is a spinner. Here the page is put in a window of
/// its own, given the time to read the fixture host (until no spinner is left and the host has
/// had nothing more to send for a while, or a hundred checks),
/// and only then drawn, layer by layer, as the strategies would.
@MainActor
enum PanelSnapshotRenderer {
    /// An iPhone 17 Pro's screen, in points.
    static let phone = CGSize(width: 402, height: 874)

    /// Two pixels a point: enough to read the references, at half the size of the device's three.
    static let scale: CGFloat = 2

    /// - Parameter isReceiving: Whether the page's host still has something to send it.
    static func image(
        of view: some View,
        style: UIUserInterfaceStyle,
        size: CGSize = phone,
        while isReceiving: @MainActor () -> Bool = { false }
    ) async -> UIImage {
        let controller = UIHostingController(rootView: view)
        // In a scene of the app: SwiftUI does not keep a window without one up to date.
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let window = scene.map(FixedStyleWindow.init(windowScene:)) ?? FixedStyleWindow()
        window.frame = CGRect(origin: .zero, size: size)
        window.fixedStyle = style
        window.rootViewController = controller
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        // Quiet for a while, not once: a page may ask for more, or subscribe, a moment after its first
        // answer, and what the last answer changed has to be drawn and settled.
        // Counted in checks and not in time, which runs on while the app is still starting.
        var checks = 0
        var quietChecks = 0
        while quietChecks < 8, checks < 100 {
            checks += 1
            try? await Task.sleep(for: .milliseconds(100))
            window.layoutIfNeeded()
            quietChecks = isLoading(window) || isReceiving() ? 0 : quietChecks + 1
        }
        hideTintedGlass(in: window.layer)

        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        return UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { context in
            window.layer.render(in: context.cgContext)
        }
    }

    /// The app runs while the tests do, and gives every window of its scene the frontend's light or dark
    /// mode (`FrontendThemeModeApplier`). This window keeps the one the picture is taken in.
    private final class FixedStyleWindow: UIWindow {
        var fixedStyle: UIUserInterfaceStyle = .unspecified {
            didSet { super.overrideUserInterfaceStyle = fixedStyle }
        }

        override var overrideUserInterfaceStyle: UIUserInterfaceStyle {
            get { super.overrideUserInterfaceStyle }
            set { super.overrideUserInterfaceStyle = fixedStyle }
        }
    }

    /// Leaves out the tinted glass behind a prominent bar button (`ConfirmButton`): one such layer makes
    /// `render(in:)` give back an empty picture of the whole window. The button's symbol is still drawn.
    private static func hideTintedGlass(in layer: CALayer) {
        if NSStringFromClass(type(of: layer)) == "CASDFLayer" {
            layer.isHidden = true
        }
        layer.sublayers?.forEach(hideTintedGlass)
    }

    /// Whether a spinner is still turning somewhere in the window.
    private static func isLoading(_ view: UIView) -> Bool {
        if let spinner = view as? UIActivityIndicatorView, spinner.isAnimating, !spinner.isHidden {
            return true
        }
        return view.subviews.contains { isLoading($0) }
    }
}
