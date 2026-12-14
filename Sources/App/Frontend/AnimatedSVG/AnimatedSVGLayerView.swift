import QuartzCore
import Shared
import UIKit

/// Plays an animated SVG natively: the document's layer tree from `SVGLayerRenderer`, fitted into
/// the view's bounds the way `preserveAspectRatio="xMidYMid meet"` fits it, with its CSS animations
/// running as Core Animation animations in the render server.
///
/// Core Animation keeps the animations attached while the view is off-screen, but drops running
/// animations when the app is suspended, so the view re-adds any that are missing when it returns
/// to a window or the app to the foreground. All of them restart together, which keeps staggered
/// keyframes in step. With Reduce Motion on the document shows its first frame instead.
final class AnimatedSVGLayerView: UIView {
    private let document: SVGDocument
    private let contentLayer: CALayer
    private let animations: [SVGLayerAnimation]
    private let reduceMotion: () -> Bool

    init(document: SVGDocument, reduceMotion: @escaping () -> Bool = { UIAccessibility.isReduceMotionEnabled }) {
        self.document = document
        let rendered = SVGLayerRenderer.render(document)
        self.contentLayer = rendered.rootLayer
        self.animations = rendered.animations
        self.reduceMotion = reduceMotion
        super.init(frame: .zero)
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
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }

    var hasAnimations: Bool { !animations.isEmpty }

    /// Whether every animation is attached. Running in the sense Core Animation knows about: a
    /// frozen frame (`showFrame(at:)`) counts too.
    var isAnimating: Bool { hasAnimations && animations.allSatisfy(\.isRunning) }

    override func layoutSubviews() {
        super.layoutSubviews()
        let viewBox = document.viewBox
        let scale = min(bounds.width / viewBox.width, bounds.height / viewBox.height)
        CATransaction.begin()
        CATransaction.setDisableActions(true)
        contentLayer.position = CGPoint(x: bounds.midX, y: bounds.midY)
        contentLayer.transform = CATransform3DMakeScale(scale, scale, 1)
        CATransaction.commit()
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        refreshAnimations()
    }

    @objc private func refreshAnimations() {
        guard window != nil, contentLayer.speed != 0 else { return }
        if reduceMotion() {
            stopAnimations()
        } else if !isAnimating {
            startAnimations(at: contentLayer.convertTime(CACurrentMediaTime(), from: nil))
        }
    }

    /// Freezes the document at `time` seconds into its timeline, for comparing frames in tests.
    func showFrame(at time: TimeInterval) {
        stopAnimations()
        // With the root layer paused, its local time (and every sublayer's) is `timeOffset`. Starting
        // at 1 rather than 0 avoids Core Animation treating a zero `beginTime` as "now".
        contentLayer.speed = 0
        contentLayer.timeOffset = 1 + time
        startAnimations(at: 1)
    }

    private func startAnimations(at beginTime: CFTimeInterval) {
        stopAnimations()
        for animation in animations {
            animation.start(at: beginTime)
        }
    }

    private func stopAnimations() {
        for animation in animations {
            animation.layer.removeAnimation(forKey: animation.key)
        }
    }
}
