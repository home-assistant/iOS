import CoreGraphics

/// Conservative user-space extents: they contain every frame of the content's animation. Used to size
/// layers that carry masks, and to find overlapping shapes in luminance masks.
enum SVGBounds {
    /// The extent of `node` in its parent's user space.
    static func extent(of node: SVGNode) -> CGRect {
        transformedExtent(contentExtent(of: node), by: node)
    }

    /// `extent`, in `node`'s user space, mapped through every transform `node` takes on.
    static func transformedExtent(_ extent: CGRect, by node: SVGNode) -> CGRect {
        guard !extent.isNull else { return extent }
        guard let track = node.animation?.tracks.first(where: { $0.property == .transform }) else {
            return extent.applying(node.transform)
        }
        return animatedExtent(extent, track: track)
    }

    private static func contentExtent(of node: SVGNode) -> CGRect {
        switch node.content {
        case let .group(children):
            return children.reduce(CGRect.null) { $0.union(extent(of: $1)) }
        case let .shape(path, paint):
            let extent = path.boundingBoxOfPath
            guard paint.stroke != nil else { return extent }
            // Miter joins can reach past half the stroke width; this covers the default limit.
            let outset = paint.strokeWidth * max(0.5, paint.miterLimit / 2)
            return extent.insetBy(dx: -outset, dy: -outset)
        }
    }

    /// CSS interpolates each transform function on its own, so bounding the range of values each
    /// function goes through, innermost first, bounds every frame.
    private static func animatedExtent(_ extent: CGRect, track: SVGAnimationTrack) -> CGRect {
        let lists = track.keyframes.map { keyframe -> [SVGTransformFunction] in
            if case let .transform(functions) = keyframe.value { return functions } else { return [] }
        }
        var resting: [SVGTransformFunction] = []
        if case let .transform(functions)? = track.resting { resting = functions }
        let timings = track.keyframes.map(\.timing)
        var result = extent
        for index in lists[0].indices.reversed() {
            let ranges = (0 ..< components(of: lists[0][index]).count).map { component in
                range(
                    of: lists.map { components(of: $0[index])[component] },
                    timings: timings,
                    including: resting.isEmpty ? nil : components(of: resting[index])[component]
                )
            }
            result = apply(lists[0][index], ranges: ranges, to: result)
        }
        return result
    }

    private static func components(of function: SVGTransformFunction) -> [CGFloat] {
        switch function {
        case let .translate(x, y), let .scale(x, y): [x, y]
        case let .rotate(degrees): [degrees]
        }
    }

    /// Every value a component takes between its keyframes, with each segment's easing allowed to
    /// overshoot as far as its control points reach.
    private static func range(
        of values: [CGFloat],
        timings: [SVGTimingFunction],
        including resting: CGFloat?
    ) -> ClosedRange<CGFloat> {
        var lower = resting.map { min($0, values[0]) } ?? values[0]
        var upper = resting.map { max($0, values[0]) } ?? values[0]
        for (index, (from, to)) in zip(values, values.dropFirst()).enumerated() {
            let timing = timings[index]
            for progress in [min(0, timing.y1, timing.y2), max(1, timing.y1, timing.y2)] {
                let value = from + CGFloat(progress) * (to - from)
                lower = min(lower, value)
                upper = max(upper, value)
            }
        }
        return lower ... upper
    }

    private static func apply(
        _ function: SVGTransformFunction,
        ranges: [ClosedRange<CGFloat>],
        to rect: CGRect
    ) -> CGRect {
        switch function {
        case .translate:
            return CGRect(
                x: rect.minX + ranges[0].lowerBound,
                y: rect.minY + ranges[1].lowerBound,
                width: rect.width + ranges[0].upperBound - ranges[0].lowerBound,
                height: rect.height + ranges[1].upperBound - ranges[1].lowerBound
            )
        case .scale:
            // Scaling is linear in the factor, so the extremes come from the extreme factors.
            let xs = [rect.minX, rect.maxX].flatMap { [$0 * ranges[0].lowerBound, $0 * ranges[0].upperBound] }
            let ys = [rect.minY, rect.maxY].flatMap { [$0 * ranges[1].lowerBound, $0 * ranges[1].upperBound] }
            return CGRect(x: xs.min()!, y: ys.min()!, width: xs.max()! - xs.min()!, height: ys.max()! - ys.min()!)
        case .rotate:
            if ranges[0].lowerBound == ranges[0].upperBound {
                return rect.applying(CGAffineTransform(rotationAngle: ranges[0].lowerBound * .pi / 180))
            }
            // A turning rectangle stays within the circle through its farthest corner.
            let radius = [
                CGPoint(x: rect.minX, y: rect.minY), CGPoint(x: rect.maxX, y: rect.minY),
                CGPoint(x: rect.minX, y: rect.maxY), CGPoint(x: rect.maxX, y: rect.maxY),
            ].map { hypot($0.x, $0.y) }.max()!
            return CGRect(x: -radius, y: -radius, width: 2 * radius, height: 2 * radius)
        }
    }
}
