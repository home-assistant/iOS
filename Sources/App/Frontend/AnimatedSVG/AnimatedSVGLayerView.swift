import QuartzCore
import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Plays an animated SVG natively: the document's layer tree from `SVGLayerRenderer`, fitted into
/// the view's bounds the way `preserveAspectRatio="xMidYMid meet"` fits it, with its CSS animations
/// running as Core Animation animations in the render server.
///
/// Core Animation keeps the animations attached while the view is off-screen, but drops running
/// animations when the app is suspended, so the view re-adds any that are missing when it returns
/// to a window or the app to the foreground. All of them restart together, which keeps staggered
/// keyframes in step. With Reduce Motion on the document shows its first frame instead.
final class AnimatedSVGLayerView: PlatformView {
    private let document: SVGDocument
    private let contentLayer: CALayer
    private let layerAnimations: [SVGLayerAnimation]
    private let reduceMotion: () -> Bool

    init(document: SVGDocument, reduceMotion: @escaping () -> Bool = AnimatedSVGLayerView.systemReducesMotion) {
        self.document = document
        let rendered = SVGLayerRenderer.render(document)
        self.contentLayer = rendered.rootLayer
        self.layerAnimations = rendered.animations
        self.reduceMotion = reduceMotion
        super.init(frame: .zero)
        #if os(macOS)
        wantsLayer = true
        layer?.addSublayer(contentLayer)
        NSWorkspace.shared.notificationCenter.addObserver(
            self,
            selector: #selector(refreshAnimations),
            name: NSWorkspace.accessibilityDisplayOptionsDidChangeNotification,
            object: nil
        )
        #else
        isOpaque = false
        backgroundColor = .clear
        isUserInteractionEnabled = false
        layer.addSublayer(contentLayer)

        for name in [
            UIApplication.willEnterForegroundNotification,
            UIAccessibility.reduceMotionStatusDidChangeNotification,
        ] {
            NotificationCenter.default.addObserver(
                self,
                selector: #selector(refreshAnimations),
                name: name,
                object: nil
            )
        }
        #endif
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var hasAnimations: Bool { !layerAnimations.isEmpty }

    /// Whether every animation is attached to its layer.
    var isAnimating: Bool { hasAnimations && layerAnimations.allSatisfy(\.isRunning) }

    private static func systemReducesMotion() -> Bool {
        #if os(macOS)
        NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
        #else
        UIAccessibility.isReduceMotionEnabled
        #endif
    }

    #if os(macOS)
    /// The drawing's origin is its top left corner, as on iOS.
    override var isFlipped: Bool { true }

    override func hitTest(_ point: NSPoint) -> NSView? { nil }

    override func layout() {
        super.layout()
        fitContent()
    }

    override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        refreshAnimations()
    }
    #else
    override func layoutSubviews() {
        super.layoutSubviews()
        fitContent()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        refreshAnimations()
    }
    #endif

    private func fitContent() {
        let viewBox = document.viewBox
        let scale = min(bounds.width / viewBox.width, bounds.height / viewBox.height)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        contentLayer.position = CGPoint(x: bounds.midX, y: bounds.midY)
        contentLayer.transform = CATransform3DMakeScale(scale, scale, 1)
        CATransaction.commit()
    }

    @objc private func refreshAnimations() {
        guard window != nil else { return }
        if reduceMotion() {
            stopAnimations()
        } else if !isAnimating {
            startAnimations(at: contentLayer.convertTime(CACurrentMediaTime(), from: nil))
        }
    }

    private func startAnimations(at beginTime: CFTimeInterval) {
        stopAnimations()
        for animation in layerAnimations {
            animation.start(at: beginTime)
        }
    }

    private func stopAnimations() {
        for animation in layerAnimations {
            animation.layer.removeAnimation(forKey: animation.key)
        }
    }
}
