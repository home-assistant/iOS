import QuartzCore

/// One Core Animation animation and the layer it runs on. `beginTime` holds the CSS delay until the
/// animation is started.
struct SVGLayerAnimation {
    let layer: CALayer
    let animation: CAKeyframeAnimation
    let key: String

    init(layer: CALayer, animation: CAKeyframeAnimation) {
        self.layer = layer
        self.animation = animation
        self.key = UUID().uuidString
    }

    /// Starts the animation at `beginTime` (in the layer's time space) plus its delay. Animations
    /// started with the same `beginTime` stay in step, which staggered keyframes rely on.
    @MainActor
    func start(at beginTime: CFTimeInterval) {
        let delay = animation.beginTime
        animation.beginTime = beginTime + delay
        // `add` copies the animation, so the template can be reset for the next start.
        layer.add(animation, forKey: key)
        animation.beginTime = delay
    }

    @MainActor
    var isRunning: Bool {
        layer.animation(forKey: key) != nil
    }
}
