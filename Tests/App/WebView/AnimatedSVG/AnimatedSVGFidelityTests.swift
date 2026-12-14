@testable import HomeAssistant
import Testing
import UIKit
import WebKit

/// Checks that the native renderer draws each bundled animated SVG the way WebKit does, frame by
/// frame through a whole loop. WebKit is the reference because it's what designers preview their
/// exports in; it is only used here, never in the app.
///
/// Both renderers draw into a window over the same opaque gray, are frozen at the same moment
/// (paused `SVGLayerRenderer` layers, `Animation.currentTime`), and the captures are compared
/// pixel by pixel after downsampling to the view's point size. Captures are written to
/// `tmp/AnimatedSVGFidelity` in the test host's container for inspection.
@MainActor
@Suite(.serialized)
struct AnimatedSVGFidelityTests {
    /// Every animated SVG bundled with the app. Add new ones here.
    nonisolated static let animatedResources = [HomeAssistantStandByView.loadingLogoResourceName]

    private static let side: CGFloat = 240
    private static let background = "#808080"
    /// A pixel counts as different when a channel is off by more than this (out of 255). Anti-aliasing
    /// differences between the two rasterizers stay below 30. So does one known WebKit quirk: it skips
    /// a group's luminance mask on children with a running transform animation, so the logo's dots
    /// come out 9/255 brighter there than the spec (and the native renderer) draws them.
    private static let channelTolerance = 40
    /// Share of differing pixels allowed per frame (115 of 57,600). The logo measures 0. Frames 50 ms
    /// apart differ by more than this, which the test checks, so a timing error can't slip under it.
    private static let maximumMismatch = 0.002

    @Test(arguments: animatedResources)
    func nativeFramesMatchWebKit(resourceName: String) async throws {
        let url = try #require(Bundle.main.url(forResource: resourceName, withExtension: "svg"))
        let svg = try String(contentsOf: url, encoding: .utf8)
        let document = try SVGParser.parse(contentsOf: url)
        let duration = try #require(Self.longestAnimation(in: document.root))

        let window = try Self.makeWindow()
        defer { window.isHidden = true }
        let native = Self.frozenContainer(document: document)
        window.addSubview(native.container)
        let webView = Self.webView(svg: svg)
        webView.frame.origin.y = Self.side
        window.addSubview(webView)
        try await Self.waitUntilLoaded(webView)

        let directory = FileManager.default.temporaryDirectory
            .appendingPathComponent("AnimatedSVGFidelity/\(resourceName)", isDirectory: true)
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        var nativeFrames: [[UInt8]] = []
        var webFrames: [[UInt8]] = []
        let steps = Int((duration / 0.05).rounded(.down))
        for step in 0 ..< steps {
            let time = Double(step) * 0.05
            native.showFrame(time)
            let nativeImage = Self.capture(native.container)
            let webImage = try await Self.capture(webView, at: time)
            let name = String(format: "t%04d", Int(time * 1000))
            try nativeImage.pngData()?.write(to: directory.appendingPathComponent("\(name)-native.png"))
            try webImage.pngData()?.write(to: directory.appendingPathComponent("\(name)-webkit.png"))

            let nativePixels = Self.pixels(of: nativeImage)
            let webPixels = Self.pixels(of: webImage)
            let mismatch = Self.mismatch(nativePixels, webPixels)
            #expect(
                mismatch <= Self.maximumMismatch,
                "\(resourceName) at \(time)s: \(String(format: "%.2f", mismatch * 100))% of pixels differ from WebKit"
            )
            nativeFrames.append(nativePixels)
            webFrames.append(webPixels)
        }

        // The comparison must be able to fail: the native frames compared with WebKit's 50 ms later
        // have to exceed the threshold somewhere in the loop. This also catches both renderers
        // agreeing on a still image.
        let shiftedMismatch = zip(nativeFrames, webFrames.dropFirst()).map { Self.mismatch($0, $1) }.max() ?? 0
        #expect(
            shiftedMismatch > Self.maximumMismatch,
            "\(resourceName): frames 50 ms apart are indistinguishable, so this test can't detect timing errors"
        )
    }

    /// The frozen frames above prove the animations are right; this proves they actually play on
    /// screen, in real time, in the view the app uses.
    @Test func liveViewAnimatesOnScreen() async throws {
        let url = try #require(Bundle.main.url(
            forResource: HomeAssistantStandByView.loadingLogoResourceName,
            withExtension: "svg"
        ))
        let window = try Self.makeWindow()
        defer { window.isHidden = true }
        let native = try Self.nativeContainer(document: SVGParser.parse(contentsOf: url))
        window.addSubview(native.container)
        #expect(native.view.isAnimating)

        var frames: [[UInt8]] = []
        for _ in 0 ..< 4 {
            frames.append(Self.pixels(of: Self.capture(native.container)))
            try await Task.sleep(for: .milliseconds(150))
        }

        let largestChange = frames.dropFirst().map { Self.mismatch($0, frames[0]) }.max() ?? 0
        #expect(largestChange > Self.maximumMismatch, "The logo should visibly move within 600 ms")
    }

    // MARK: - Rendering

    private static func makeWindow() throws -> UIWindow {
        let scene = try #require(UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first)
        let window = UIWindow(windowScene: scene)
        window.frame = CGRect(x: 0, y: 0, width: side, height: side * 2)
        window.windowLevel = .alert + 1
        window.isHidden = false
        return window
    }

    /// The renderer's layers, fitted the way `AnimatedSVGLayerView` fits them and paused, so any moment
    /// of the timeline can be shown.
    private static func frozenContainer(
        document: SVGDocument
    ) -> (container: UIView, showFrame: (TimeInterval) -> Void) {
        let container = grayContainer()
        let rendered = SVGLayerRenderer.render(document)
        let root = rendered.rootLayer
        let scale = min(side / document.viewBox.width, side / document.viewBox.height)
        root.position = CGPoint(x: side / 2, y: side / 2)
        root.transform = CATransform3DMakeScale(scale, scale, 1)
        // Paused, the root's local time (and every sublayer's) is its `timeOffset`. The animations
        // begin at 1 rather than 0, which Core Animation would read as "now".
        root.speed = 0
        container.layer.addSublayer(root)
        return (container, { time in
            root.timeOffset = 1 + time
            for animation in rendered.animations {
                animation.layer.removeAnimation(forKey: animation.key)
                animation.start(at: 1)
            }
        })
    }

    private static func grayContainer() -> UIView {
        let container = UIView(frame: CGRect(x: 0, y: 0, width: side, height: side))
        container.backgroundColor = UIColor(red: 128 / 255, green: 128 / 255, blue: 128 / 255, alpha: 1)
        return container
    }

    private static func nativeContainer(document: SVGDocument) -> (container: UIView, view: AnimatedSVGLayerView) {
        let container = grayContainer()
        let view = AnimatedSVGLayerView(document: document, reduceMotion: { false })
        view.frame = container.bounds
        container.addSubview(view)
        view.layoutIfNeeded()
        return (container, view)
    }

    private static func webView(svg: String) -> WKWebView {
        let webView = WKWebView(frame: CGRect(x: 0, y: 0, width: side, height: side))
        webView.isOpaque = true
        webView.scrollView.isScrollEnabled = false
        webView.loadHTMLString(
            """
            <!DOCTYPE html><html><head>
            <meta name="viewport" content="width=device-width, initial-scale=1">
            <style>
            html, body { margin: 0; height: 100%; background: \(background); overflow: hidden; }
            svg { width: 100%; height: 100%; display: block; }
            </style></head><body>\(svg)</body></html>
            """,
            baseURL: nil
        )
        return webView
    }

    private static func waitUntilLoaded(_ webView: WKWebView) async throws {
        for _ in 0 ..< 200 {
            if !webView.isLoading,
               try await webView.evaluateJavaScript("document.readyState") as? String == "complete" {
                return
            }
            try await Task.sleep(for: .milliseconds(50))
        }
        Issue.record("WebKit did not finish loading the SVG")
    }

    private static func capture(_ view: UIView) -> UIImage {
        UIGraphicsImageRenderer(bounds: view.bounds).image { _ in
            view.drawHierarchy(in: view.bounds, afterScreenUpdates: true)
        }
    }

    /// Pauses every animation of the page at `time` and snapshots the next painted frame.
    private static func capture(_ webView: WKWebView, at time: TimeInterval) async throws -> UIImage {
        let animationCount = try await webView.callAsyncJavaScript(
            """
            const animations = document.getAnimations();
            animations.forEach(animation => { animation.pause(); animation.currentTime = time; });
            await new Promise(resolve => requestAnimationFrame(() => requestAnimationFrame(resolve)));
            return animations.length;
            """,
            arguments: ["time": time * 1000],
            contentWorld: .page
        ) as? Int
        #expect((animationCount ?? 0) > 0, "WebKit found no animations to pause")
        return try await webView.takeSnapshot(configuration: nil)
    }

    // MARK: - Comparison

    /// RGBA bytes at one pixel per point, so both captures are compared at the same resolution.
    private static func pixels(of image: UIImage) -> [UInt8] {
        let size = Int(side)
        var pixels = [UInt8](repeating: 0, count: size * size * 4)
        guard let cgImage = image.cgImage else { return pixels }
        pixels.withUnsafeMutableBytes { buffer in
            let context = CGContext(
                data: buffer.baseAddress,
                width: size,
                height: size,
                bitsPerComponent: 8,
                bytesPerRow: size * 4,
                space: CGColorSpace(name: CGColorSpace.sRGB)!,
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            )
            context?.interpolationQuality = .high
            context?.draw(cgImage, in: CGRect(x: 0, y: 0, width: size, height: size))
        }
        return pixels
    }

    /// Share of pixels whose color differs by more than `channelTolerance` in any channel.
    private static func mismatch(_ lhs: [UInt8], _ rhs: [UInt8]) -> Double {
        var differing = 0
        for pixel in stride(from: 0, to: lhs.count, by: 4) {
            let difference = (0 ..< 3).map { abs(Int(lhs[pixel + $0]) - Int(rhs[pixel + $0])) }.max() ?? 0
            if difference > channelTolerance {
                differing += 1
            }
        }
        return Double(differing) / Double(lhs.count / 4)
    }

    /// The loop length to sample: the longest animation's iteration plus its delay.
    private static func longestAnimation(in node: SVGNode) -> TimeInterval? {
        let own = node.animation.map { $0.duration + max(0, $0.delay) }
        guard case let .group(children) = node.content else { return own }
        return (children.compactMap(longestAnimation) + [own].compactMap { $0 }).max()
    }
}
