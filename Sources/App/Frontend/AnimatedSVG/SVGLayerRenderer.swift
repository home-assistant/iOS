import QuartzCore
import UIKit

/// Builds a Core Animation layer tree for an `SVGDocument`, plus the animations that play it.
///
/// Every element becomes a container layer whose coordinate space is the element's user space, so
/// SVG transforms, masks and paths carry over unchanged. Container layers have empty bounds at the
/// parent's origin, which makes `transform` act around the user-space origin exactly as SVG's does.
/// Layers that carry a mask get real bounds (the mask's extent) because Core Animation renders a
/// mask into the masked layer's bounds.
///
/// An animated transform becomes one layer per transform function (`translate`, `scale`,
/// `rotate`), each animating its own key path, because CSS interpolates the functions separately:
/// interpolating the combined matrix would, for example, shrink a shape mid-rotation.
@MainActor
enum SVGLayerRenderer {
    struct Rendered {
        /// Spans the document's `viewBox` in its own coordinates and clips to it, like an `<svg>`.
        let rootLayer: CALayer
        let animations: [SVGLayerAnimation]
    }

    static func render(_ document: SVGDocument) -> Rendered {
        var builder = Builder(masks: document.masks)
        let rootLayer = CALayer()
        rootLayer.bounds = document.viewBox
        rootLayer.masksToBounds = true
        rootLayer.addSublayer(builder.layer(for: document.root, mode: .normal))
        return Rendered(rootLayer: rootLayer, animations: builder.animations)
    }

    private enum PaintMode {
        case normal
        /// Inside a luminance mask: a color's luminance becomes the mask's alpha.
        case luminanceMask
        /// Inside a clip path: geometry only, fully opaque, no stroke.
        case clip
    }

    private struct Builder {
        let masks: [String: SVGMask]
        var animations: [SVGLayerAnimation] = []

        mutating func layer(for node: SVGNode, mode: PaintMode) -> CALayer {
            let outer = CALayer()
            Self.placeAtOrigin(outer)
            outer.opacity = mode == .clip ? 1 : Float(node.opacity)

            let transformTrack = node.animation?.tracks.first { $0.property == .transform }
            var inner = outer
            if let transformTrack, let animation = node.animation {
                inner = addTransformChain(to: outer, track: transformTrack, animation: animation)
            } else if !node.transform.isIdentity {
                outer.transform = CATransform3DMakeAffineTransform(node.transform)
            }
            if let animation = node.animation, mode != .clip,
               let track = animation.tracks.first(where: { $0.property == .opacity }) {
                outer.opacity = Float(Self.number(track.keyframes[0].value))
                animations.append(SVGLayerAnimation(
                    layer: outer,
                    animation: Self.keyframeAnimation("opacity", track: track, animation: animation) {
                        NSNumber(value: Float(Self.number($0)))
                    }
                ))
            }

            if let maskID = node.maskID, let mask = masks[maskID] {
                inner = applyMask(mask, to: inner)
            }
            if let clipID = node.clipPathID, let clip = masks[clipID] {
                inner = applyMask(SVGMask(kind: .clip, children: clip.children), to: inner)
            }

            switch node.content {
            case let .group(children):
                for child in children {
                    inner.addSublayer(layer(for: child, mode: mode))
                }
            case let .shape(path, paint):
                inner.addSublayer(shapeLayer(path: path, paint: paint, node: node, mode: mode))
            }
            return outer
        }

        /// Nests one layer per transform function under `outer` and returns the innermost one.
        private mutating func addTransformChain(
            to outer: CALayer,
            track: SVGAnimationTrack,
            animation: SVGAnimation
        ) -> CALayer {
            guard case let .transform(restingFunctions) = track.keyframes[0].value else { return outer }
            var parent = outer
            for (index, resting) in restingFunctions.enumerated() {
                let layer = CALayer()
                Self.placeAtOrigin(layer)
                layer.transform = CATransform3DMakeAffineTransform(resting.affineTransform)
                parent.addSublayer(layer)
                parent = layer

                func function(_ value: SVGAnimatedValue) -> SVGTransformFunction {
                    guard case let .transform(functions) = value else { return resting }
                    return functions[index]
                }
                let components: [(String, (SVGTransformFunction) -> Any)]
                switch resting {
                case .translate:
                    components = [("transform.translation", { function in
                        guard case let .translate(x, y) = function else { return NSValue(cgSize: .zero) }
                        return NSValue(cgSize: CGSize(width: x, height: y))
                    })]
                case .scale:
                    components = [
                        ("transform.scale.x", { function in
                            guard case let .scale(x, _) = function else { return 1 }
                            return NSNumber(value: Double(x))
                        }),
                        ("transform.scale.y", { function in
                            guard case let .scale(_, y) = function else { return 1 }
                            return NSNumber(value: Double(y))
                        }),
                    ]
                case .rotate:
                    components = [("transform.rotation.z", { function in
                        guard case let .rotate(degrees) = function else { return 0 }
                        return NSNumber(value: Double(degrees) * .pi / 180)
                    })]
                }
                for (keyPath, value) in components {
                    animations.append(SVGLayerAnimation(
                        layer: layer,
                        animation: Self.keyframeAnimation(keyPath, track: track, animation: animation) {
                            value(function($0))
                        }
                    ))
                }
            }
            return parent
        }

        /// Masks `layer` with `mask`'s content and returns the layer content should be added to.
        private mutating func applyMask(_ mask: SVGMask, to masked: CALayer) -> CALayer {
            let target: CALayer
            if masked.mask == nil {
                target = masked
            } else {
                // Already masked (a mask and a clip path): the second one goes on a nested layer.
                target = CALayer()
                masked.addSublayer(target)
            }
            let mode: PaintMode = switch mask.kind {
            case .luminance: .luminanceMask
            case .alpha: .normal
            case .clip: .clip
            }
            let maskLayer = CALayer()
            for child in mask.children {
                maskLayer.addSublayer(layer(for: child, mode: mode))
            }
            let extent = mask.children.reduce(CGRect.null) { $0.union(SVGBounds.extent(of: $1)) }
            Self.place(target, bounds: extent)
            Self.place(maskLayer, bounds: extent)
            target.mask = maskLayer
            return target
        }

        private mutating func shapeLayer(
            path: CGPath,
            paint: SVGPaint,
            node: SVGNode,
            mode: PaintMode
        ) -> CAShapeLayer {
            let layer = CAShapeLayer()
            Self.placeAtOrigin(layer)
            layer.path = path
            layer.fillRule = paint.fillRuleEvenOdd ? .evenOdd : .nonZero
            switch mode {
            case .normal:
                layer.fillColor = paint.fill
                layer.strokeColor = paint.stroke
            case .luminanceMask:
                layer.fillColor = paint.fill.map(Self.luminanceMaskColor)
                layer.strokeColor = paint.stroke.map(Self.luminanceMaskColor)
            case .clip:
                layer.fillColor = UIColor.white.cgColor
                layer.strokeColor = nil
            }
            layer.lineWidth = paint.strokeWidth
            layer.lineCap = switch paint.lineCap {
            case .butt: .butt
            case .round: .round
            case .square: .square
            }
            layer.lineJoin = switch paint.lineJoin {
            case .miter: .miter
            case .round: .round
            case .bevel: .bevel
            }
            layer.miterLimit = paint.miterLimit
            layer.lineDashPattern = paint.dashArray.isEmpty ? nil : paint.dashArray.map { NSNumber(value: Double($0)) }
            layer.lineDashPhase = paint.dashOffset

            guard let animation = node.animation, mode != .clip else { return layer }
            for track in animation.tracks {
                switch track.property {
                case .fill:
                    let color: (SVGAnimatedValue) -> CGColor = { value in
                        guard case let .color(color) = value else { return UIColor.clear.cgColor }
                        return mode == .luminanceMask ? Self.luminanceMaskColor(color) : color
                    }
                    layer.fillColor = color(track.keyframes[0].value)
                    animations.append(SVGLayerAnimation(
                        layer: layer,
                        animation: Self.keyframeAnimation("fillColor", track: track, animation: animation, value: color)
                    ))
                case .strokeDashOffset:
                    layer.lineDashPhase = Self.number(track.keyframes[0].value)
                    animations.append(SVGLayerAnimation(
                        layer: layer,
                        animation: Self.keyframeAnimation("lineDashPhase", track: track, animation: animation) {
                            NSNumber(value: Double(Self.number($0)))
                        }
                    ))
                case .transform, .opacity:
                    break
                }
            }
            return layer
        }

        // MARK: Helpers

        private static func luminanceMaskColor(_ color: CGColor) -> CGColor {
            CGColor(gray: 1, alpha: SVGValueParser.luminance(of: color) * color.alpha)
        }

        private static func number(_ value: SVGAnimatedValue) -> CGFloat {
            guard case let .number(number) = value else { return 0 }
            return number
        }

        /// Empty bounds whose origin sits on the parent's user-space origin.
        private static func placeAtOrigin(_ layer: CALayer) {
            layer.bounds = .zero
            layer.position = .zero
        }

        /// Real bounds, with the anchor point moved to the user-space origin so transforms still
        /// pivot around it and the layer's coordinates still match its parent's.
        private static func place(_ layer: CALayer, bounds: CGRect) {
            let bounds = bounds.isNull || bounds.isEmpty ? CGRect(x: 0, y: 0, width: 1, height: 1) : bounds
            layer.bounds = bounds
            layer.anchorPoint = CGPoint(x: -bounds.minX / bounds.width, y: -bounds.minY / bounds.height)
            layer.position = .zero
        }

        static func keyframeAnimation(
            _ keyPath: String,
            track: SVGAnimationTrack,
            animation: SVGAnimation,
            value: (SVGAnimatedValue) -> Any
        ) -> CAKeyframeAnimation {
            var keyframes = track.keyframes
            var reversed = false
            if animation.direction == .reverse || animation.direction == .alternateReverse {
                // Played backwards: same curve mirrored in time, timing functions included.
                keyframes = keyframes.reversed().map { keyframe in
                    var keyframe = keyframe
                    keyframe.offset = 1 - keyframe.offset
                    return keyframe
                }
                reversed = true
            }
            let result = CAKeyframeAnimation(keyPath: keyPath)
            result.values = keyframes.map { value($0.value) }
            result.keyTimes = keyframes.map { NSNumber(value: $0.offset) }
            result.timingFunctions = zip(keyframes, keyframes.dropFirst()).map { from, to in
                // A segment's easing belongs to the keyframe it starts from in forward time, which is
                // the later keyframe once the list is reversed.
                let timing = reversed ? to.timing.reversed : from.timing
                return CAMediaTimingFunction(
                    controlPoints: Float(timing.x1), Float(timing.y1), Float(timing.x2), Float(timing.y2)
                )
            }
            result.calculationMode = .linear
            result.duration = animation.duration
            let alternates = animation.direction == .alternate || animation.direction == .alternateReverse
            result.autoreverses = alternates
            // An autoreversing repeat covers two CSS iterations.
            let repeats = alternates ? animation.iterationCount / 2 : animation.iterationCount
            result.repeatCount = repeats.isInfinite ? .infinity : Float(repeats)
            result.fillMode = switch animation.fillMode {
            case .none: .removed
            case .forwards: .forwards
            case .backwards: .backwards
            case .both: .both
            }
            // Running animations are otherwise dropped when the app is suspended.
            result.isRemovedOnCompletion = false
            result.beginTime = animation.delay
            return result
        }
    }
}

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

/// Conservative user-space extents, used to size layers that carry masks.
enum SVGBounds {
    static func extent(of node: SVGNode) -> CGRect {
        var extent: CGRect
        switch node.content {
        case let .group(children):
            extent = children.reduce(CGRect.null) { $0.union(Self.extent(of: $1)) }
        case let .shape(path, paint):
            extent = path.boundingBoxOfPath
            if paint.stroke != nil {
                // Miter joins can reach past half the stroke width; this covers the default limit.
                let outset = paint.strokeWidth * max(0.5, paint.miterLimit / 2)
                extent = extent.insetBy(dx: -outset, dy: -outset)
            }
        }
        guard !extent.isNull else { return extent }
        let transformTrack = node.animation?.tracks.first { $0.property == .transform }
        guard let transformTrack else {
            return extent.applying(node.transform)
        }
        // Union of every keyframe's transform, padded for what happens between keyframes.
        let animated = transformTrack.keyframes.reduce(CGRect.null) { result, keyframe in
            guard case let .transform(functions) = keyframe.value else { return result }
            return result.union(extent.applying(SVGValueParser.affineTransform(functions)))
        }
        return animated.insetBy(dx: -animated.width * 0.1, dy: -animated.height * 0.1)
    }
}
