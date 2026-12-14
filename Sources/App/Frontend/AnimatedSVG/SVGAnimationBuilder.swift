import CoreGraphics
import Foundation

/// Turns an element's CSS `animation` and the `@keyframes` it names into an `SVGAnimation`, with one
/// track per animated property.
struct SVGAnimationBuilder {
    let styleSheet: SVGStyleSheet

    private struct Settings {
        var name: String?
        var duration: TimeInterval = 0
        var delay: TimeInterval = 0
        var timing: SVGTimingFunction = .ease
        var iterationCount: Double = 1
        var direction: SVGAnimation.Direction = .normal
        var fillMode: SVGAnimation.FillMode = .none
    }

    /// - Parameter restingTransform: the element's own transform as interpolatable functions, used for
    ///   keyframes that leave `transform` out; `nil` when it has a matrix or skew.
    func animation(
        properties: [String: String],
        node: SVGNode,
        restingTransform: [SVGTransformFunction]?
    ) throws -> SVGAnimation? {
        var settings = Settings()
        if let shorthand = properties["animation"] {
            try apply(shorthand: shorthand, to: &settings)
        }
        try apply(longhands: properties, to: &settings)
        guard let name = settings.name, name != "none", settings.duration > 0 else { return nil }
        guard let blocks = styleSheet.keyframes[name] else {
            throw SVGParser.Error.invalid("animation \(name) has no @keyframes")
        }
        let resting = RestingValues(node: node, transform: restingTransform)
        let tracks = try tracks(from: blocks, defaultTiming: settings.timing, resting: resting)
        guard !tracks.isEmpty else { return nil }
        // The element shows its own value before a delay without a backwards fill, and after a finite
        // animation without a forwards fill. A matrix transform can't be shown by the per-function
        // transform layers the renderer animates.
        let showsResting = (settings.delay > 0 && ![.backwards, .both].contains(settings.fillMode))
            || (settings.iterationCount.isFinite && ![.forwards, .both].contains(settings.fillMode))
        if showsResting, tracks.contains(where: { $0.resting == nil }) {
            throw SVGParser.Error.unsupported("an animation that shows the element's own matrix transform")
        }
        return SVGAnimation(
            duration: settings.duration,
            delay: settings.delay,
            iterationCount: settings.iterationCount,
            direction: settings.direction,
            fillMode: settings.fillMode,
            tracks: tracks
        )
    }

    // MARK: - Animation properties

    private func apply(shorthand: String, to settings: inout Settings) throws {
        let tokens = Self.tokens(in: shorthand)
        if tokens.contains(",") {
            throw SVGParser.Error.unsupported("more than one animation on an element")
        }
        var sawDuration = false
        for token in tokens {
            if let time = try? SVGValueParser.time(token) {
                // The first time is the duration, the second the delay.
                if sawDuration {
                    settings.delay = time
                } else {
                    settings.duration = time
                    sawDuration = true
                }
            } else if let timing = try? SVGValueParser.timingFunction(token) {
                settings.timing = timing
            } else if try !Self.applyKeyword(token, to: &settings) {
                settings.name = token
            }
        }
    }

    /// Applies a shorthand keyword (iteration count, direction, fill mode, play state) and returns
    /// whether `token` was one.
    private static func applyKeyword(_ token: String, to settings: inout Settings) throws -> Bool {
        switch token {
        case "infinite":
            settings.iterationCount = .infinity
        case "running":
            break
        case "paused":
            throw SVGParser.Error.unsupported("animation-play-state paused")
        case "step-start", "step-end", _ where token.hasPrefix("steps("):
            throw SVGParser.Error.unsupported("timing function \(token)")
        default:
            if let count = Double(token) {
                settings.iterationCount = count
            } else if let direction = SVGAnimation.Direction(rawValue: token) {
                settings.direction = direction
            } else if let fillMode = SVGAnimation.FillMode(rawValue: token) {
                settings.fillMode = fillMode
            } else {
                return false
            }
        }
        return true
    }

    private func apply(longhands properties: [String: String], to settings: inout Settings) throws {
        for (property, value) in properties where property.hasPrefix("animation-") {
            if value.contains(","), property != "animation-timing-function" {
                throw SVGParser.Error.unsupported("more than one animation on an element")
            }
            switch property {
            case "animation-name": settings.name = value
            case "animation-duration": settings.duration = try SVGValueParser.time(value)
            case "animation-delay": settings.delay = try SVGValueParser.time(value)
            case "animation-timing-function": settings.timing = try SVGValueParser.timingFunction(value)
            case "animation-iteration-count":
                settings.iterationCount = try value == "infinite" ? .infinity : Double(SVGValueParser.number(value))
            case "animation-direction":
                guard let direction = SVGAnimation.Direction(rawValue: value) else {
                    throw SVGParser.Error.invalid("animation-direction \(value)")
                }
                settings.direction = direction
            case "animation-fill-mode":
                guard let fillMode = SVGAnimation.FillMode(rawValue: value) else {
                    throw SVGParser.Error.invalid("animation-fill-mode \(value)")
                }
                settings.fillMode = fillMode
            case "animation-play-state":
                if value != "running" {
                    throw SVGParser.Error.unsupported("animation-play-state \(value)")
                }
            default:
                throw SVGParser.Error.unsupported(property)
            }
        }
    }

    /// Splits on whitespace outside parentheses; a top-level comma comes back as its own token.
    private static func tokens(in value: String) -> [String] {
        var tokens: [String] = []
        var current = ""
        var depth = 0
        for character in value {
            switch character {
            case "(":
                depth += 1
                current.append(character)
            case ")":
                depth -= 1
                current.append(character)
            case "," where depth == 0:
                if !current.isEmpty { tokens.append(current) }
                tokens.append(",")
                current = ""
            case _ where character.isWhitespace && depth == 0:
                if !current.isEmpty { tokens.append(current) }
                current = ""
            default:
                current.append(character)
            }
        }
        if !current.isEmpty { tokens.append(current) }
        return tokens
    }

    // MARK: - Keyframes

    private struct RestingValues {
        let node: SVGNode
        let transform: [SVGTransformFunction]?

        func value(for property: SVGAnimatedProperty) throws -> SVGAnimatedValue {
            switch property {
            case .transform:
                guard let transform else {
                    throw SVGParser.Error.unsupported("keyframes that omit transform on a matrix-transformed element")
                }
                return .transform(transform)
            case .opacity:
                return .number(node.opacity)
            case .fill:
                guard let fill = try paint(for: property).fill else {
                    throw SVGParser.Error.unsupported("fill animation from fill none")
                }
                return .color(fill)
            case .strokeDashOffset:
                return try .number(paint(for: property).dashOffset)
            }
        }

        /// The element's own value in the keyframes' terms, for the layer to show when the animation
        /// isn't applied, or `nil` for a transform that can't be written with the keyframes'
        /// functions.
        func modelValue(for property: SVGAnimatedProperty, keyframes: [SVGKeyframe]) throws -> SVGAnimatedValue? {
            switch property {
            case .transform:
                guard case let .transform(animated) = keyframes[0].value else { return nil }
                if transform == [] {
                    return .transform(animated.map(\.identity))
                }
                return transform?.map(\.kind) == animated.map(\.kind) ? transform.map { .transform($0) } : nil
            case .fill:
                // `fill="none"` draws nothing, like a transparent fill.
                return try .color(paint(for: property).fill ?? CGColor(gray: 0, alpha: 0))
            case .opacity, .strokeDashOffset:
                return try value(for: property)
            }
        }

        /// Paint properties animate on shapes only: on a group they'd have to be inherited into every
        /// descendant, keyframe by keyframe.
        func paint(for property: SVGAnimatedProperty) throws -> SVGPaint {
            guard case let .shape(_, paint) = node.content else {
                throw SVGParser.Error.unsupported("\(property) animation on a group")
            }
            return paint
        }
    }

    private func tracks(
        from blocks: [SVGStyleSheet.KeyframeBlock],
        defaultTiming: SVGTimingFunction,
        resting: RestingValues
    ) throws -> [SVGAnimationTrack] {
        var keyframesByProperty: [SVGAnimatedProperty: [Double: SVGKeyframe]] = [:]
        for block in blocks {
            let timing = try block.declarations.last(where: { $0.property == "animation-timing-function" })
                .map { try SVGValueParser.timingFunction($0.value) } ?? defaultTiming
            for declaration in block.declarations where declaration.property != "animation-timing-function" {
                let (animated, parsed) = try Self.keyframeValue(
                    property: declaration.property,
                    value: declaration.value
                )
                for offset in block.offsets {
                    keyframesByProperty[animated, default: [:]][offset] = SVGKeyframe(
                        offset: offset,
                        value: parsed,
                        timing: timing
                    )
                }
            }
        }

        return try keyframesByProperty.keys.sorted(by: { "\($0)" < "\($1)" }).map { property in
            var keyframes = keyframesByProperty[property, default: [:]].values.sorted { $0.offset < $1.offset }
            if property == .fill || property == .strokeDashOffset {
                _ = try resting.paint(for: property)
            }
            // A property missing from the first or last keyframe animates from / to its resting value.
            if keyframes.first?.offset != 0 {
                try keyframes.insert(
                    SVGKeyframe(offset: 0, value: resting.value(for: property), timing: defaultTiming),
                    at: 0
                )
            }
            if keyframes.last?.offset != 1 {
                try keyframes.append(SVGKeyframe(offset: 1, value: resting.value(for: property), timing: defaultTiming))
            }
            if property == .transform {
                try Self.checkMatchingTransforms(keyframes)
            }
            return try SVGAnimationTrack(
                property: property,
                keyframes: keyframes,
                resting: resting.modelValue(for: property, keyframes: keyframes)
            )
        }
    }

    private static func keyframeValue(
        property: String,
        value: String
    ) throws -> (SVGAnimatedProperty, SVGAnimatedValue) {
        switch property {
        case "transform":
            return try (.transform, .transform(SVGValueParser.cssTransform(value)))
        case "opacity":
            return try (.opacity, .number(min(1, max(0, SVGValueParser.number(value)))))
        case "fill":
            guard let color = try SVGValueParser.paint(value) else {
                throw SVGParser.Error.unsupported("fill animation to none")
            }
            return (.fill, .color(color))
        case "stroke-dashoffset":
            return try (.strokeDashOffset, .number(SVGValueParser.length(value)))
        default:
            throw SVGParser.Error.unsupported("animated property \(property)")
        }
    }

    /// CSS interpolates two transform lists function by function only when they have the same
    /// functions in the same order; otherwise it falls back to matrix interpolation, which the
    /// renderer does not reproduce.
    private static func checkMatchingTransforms(_ keyframes: [SVGKeyframe]) throws {
        let shapes = keyframes.map { keyframe -> [Int] in
            guard case let .transform(functions) = keyframe.value else { return [] }
            return functions.map(\.kind)
        }
        guard Set(shapes).count == 1 else {
            throw SVGParser.Error.unsupported("keyframes with different transform functions")
        }
    }
}
