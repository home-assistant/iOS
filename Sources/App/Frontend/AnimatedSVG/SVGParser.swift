import CoreGraphics
import Foundation

/// Parses an animated SVG into an `SVGDocument`, or throws when it uses anything outside the subset
/// `SVGLayerRenderer` can reproduce exactly. See `SVGDocument` for the subset.
///
/// Strict on purpose: a designer's new export either renders the way WebKit renders it or fails
/// `AnimatedSVGFidelityTests`, instead of quietly dropping an effect.
final class SVGParser {
    enum Error: Swift.Error, Equatable, CustomStringConvertible {
        /// Valid SVG that uses a feature the renderer does not reproduce.
        case unsupported(String)
        /// Malformed SVG.
        case invalid(String)

        var description: String {
            switch self {
            case let .unsupported(feature): "Unsupported SVG feature: \(feature)"
            case let .invalid(reason): "Invalid SVG: \(reason)"
            }
        }
    }

    static func parse(contentsOf url: URL) throws -> SVGDocument {
        try parse(data: Data(contentsOf: url))
    }

    static func parse(data: Data) throws -> SVGDocument {
        let root = try SVGXMLTree.parse(data)
        return try SVGParser().document(from: root)
    }

    private var styleSheet = SVGStyleSheet()
    private var masks: [String: SVGMask] = [:]

    private init() {}

    private func document(from root: SVGXMLTree.Element) throws -> SVGDocument {
        guard root.name == "svg" else {
            throw Error.invalid("root element is <\(root.name)>, not <svg>")
        }
        for style in root.descendants(named: "style") {
            try styleSheet.append(css: style.text)
        }
        let viewBox = try viewBox(of: root)
        // The root is a group like any other: its opacity, transform, mask and animation apply.
        let rootNode = try node(from: root, inherited: SVGPaint(), isRoot: true) ?? SVGNode(content: .group([]))
        return SVGDocument(
            viewBox: viewBox,
            size: size(of: root, viewBox: viewBox),
            fitsItsViewBoxWhole: Self.fitsViewBoxWhole(root.attributes["preserveAspectRatio"]),
            root: rootNode,
            masks: masks
        )
    }

    /// Whether a `preserveAspectRatio` is the default one, `xMidYMid meet`, written out or left out.
    private static func fitsViewBoxWhole(_ preserveAspectRatio: String?) -> Bool {
        guard let preserveAspectRatio else {
            return true
        }
        let words = preserveAspectRatio.split(separator: " ")
        return words.first == "xMidYMid" && words.dropFirst().allSatisfy { $0 == "meet" }
    }

    /// The root's `width` and `height` when both are lengths (not a share of whatever holds the
    /// document), otherwise the size of its `viewBox`.
    private func size(of root: SVGXMLTree.Element, viewBox: CGRect) -> CGSize {
        guard let width = root.attributes["width"].flatMap({ try? SVGValueParser.length($0) }),
              let height = root.attributes["height"].flatMap({ try? SVGValueParser.length($0) }),
              width > 0, height > 0 else {
            return viewBox.size
        }
        return CGSize(width: width, height: height)
    }

    private func viewBox(of root: SVGXMLTree.Element) throws -> CGRect {
        if let viewBox = root.attributes["viewBox"] {
            var scanner = SVGNumberScanner(viewBox)
            let numbers = try scanner.scanNumbers()
            guard numbers.count == 4, numbers[2] > 0, numbers[3] > 0 else {
                throw Error.invalid("viewBox \"\(viewBox)\"")
            }
            return CGRect(x: numbers[0], y: numbers[1], width: numbers[2], height: numbers[3])
        }
        guard let width = root.attributes["width"], let height = root.attributes["height"] else {
            throw Error.invalid("root <svg> needs a viewBox or a width and height")
        }
        return try CGRect(x: 0, y: 0, width: SVGValueParser.length(width), height: SVGValueParser.length(height))
    }

    // MARK: - Elements

    private func children(of element: SVGXMLTree.Element, inherited: SVGPaint) throws -> [SVGNode] {
        try element.children.compactMap { try node(from: $0, inherited: inherited) }
    }

    /// Elements that carry no rendering and are skipped with their content.
    private static let ignoredElements: Set<String> = ["title", "desc", "metadata", "style"]
    private static let shapeElements: Set<String> = [
        "path", "rect", "circle", "ellipse", "line", "polyline", "polygon",
    ]

    private func node(from element: SVGXMLTree.Element, inherited: SVGPaint, isRoot: Bool = false) throws -> SVGNode? {
        if try registersWithoutRendering(element, inherited: inherited) {
            return nil
        }
        guard element.name == "g" || isRoot || Self.shapeElements.contains(element.name) else {
            throw Error.unsupported("<\(element.name)> element")
        }

        let properties = properties(of: element)
        try checkSupported(properties, on: element)
        if properties["display"] == "none" {
            return nil
        }
        if let visibility = properties["visibility"], visibility != "visible" {
            throw Error.unsupported("visibility \(visibility)")
        }

        let paint = try paint(from: properties, inherited: inherited)
        var node = try SVGNode(content: content(of: element, paint: paint))
        let transformFunctions = try applyTransform(properties["transform"], of: element, to: &node)
        if let opacity = properties["opacity"] {
            node.opacity = try min(1, max(0, SVGValueParser.number(opacity)))
        }
        node.maskID = try reference(properties["mask"], kind: "mask")
        node.clipPathID = try reference(properties["clip-path"], kind: "clip-path")
        node.animation = try SVGAnimationBuilder(styleSheet: styleSheet).animation(
            properties: properties,
            node: node,
            restingTransform: transformFunctions
        )
        return node
    }

    /// Handles elements that never render themselves: metadata is skipped, and definitions (which may
    /// sit anywhere, even inside the element they mask) are registered for later reference.
    private func registersWithoutRendering(_ element: SVGXMLTree.Element, inherited: SVGPaint) throws -> Bool {
        if Self.ignoredElements.contains(element.name) || element.isForeignNamespace {
            return true
        }
        switch element.name {
        case "defs":
            let paint = try paint(from: properties(of: element), inherited: inherited)
            for child in element.children {
                try registerDefinition(child, inherited: paint)
            }
            return true
        case "mask", "clipPath":
            try registerDefinition(element, inherited: inherited)
            return true
        default:
            return false
        }
    }

    private func content(of element: SVGXMLTree.Element, paint: SVGPaint) throws -> SVGNode.Content {
        if element.name == "g" || element.name == "svg" {
            return try .group(children(of: element, inherited: paint))
        }
        // Shapes have no children that render; anything there (SMIL `<animate>`, say) would be lost.
        if let child = element.children.first(where: {
            !Self.ignoredElements.contains($0.name) && !$0.isForeignNamespace
        }) {
            throw Error.unsupported("<\(child.name)> inside <\(element.name)>")
        }
        return try .shape(SVGShapeGeometry.path(for: element), paint)
    }

    /// Sets the node's transform and returns it as interpolatable functions, or `nil` when it uses a
    /// matrix or skew.
    private func applyTransform(
        _ transform: String?,
        of element: SVGXMLTree.Element,
        to node: inout SVGNode
    ) throws -> [SVGTransformFunction]? {
        guard let transform else { return [] }
        // The attribute and the CSS property have different syntaxes (CSS needs units and commas).
        if element.attributes["transform"] == transform {
            let parsed = try SVGValueParser.transformAttribute(transform)
            node.transform = parsed.transform
            return parsed.functions
        }
        let functions = try SVGValueParser.cssTransform(transform)
        node.transform = SVGValueParser.affineTransform(functions)
        return functions
    }

    private func registerDefinition(_ element: SVGXMLTree.Element, inherited: SVGPaint) throws {
        switch element.name {
        case "mask", "clipPath":
            guard let id = element.attributes["id"] else { return }
            let properties = properties(of: element)
            try checkSupported(properties, on: element)
            if element.name == "mask" {
                if let units = properties["maskcontentunits"], units != "userSpaceOnUse" {
                    throw Error.unsupported("maskContentUnits \(units)")
                }
            } else if let units = properties["clippathunits"], units != "userSpaceOnUse" {
                throw Error.unsupported("clipPathUnits \(units)")
            }
            if element.attributes["transform"] != nil {
                throw Error.unsupported("transform on <\(element.name)>")
            }
            let kind: SVGMask.Kind
            switch (element.name, properties["mask-type"]) {
            case ("clipPath", _): kind = .clip
            case (_, "alpha"): kind = .alpha
            case (_, nil), (_, "luminance"): kind = .luminance
            case let (_, type?): throw Error.unsupported("mask-type \(type)")
            }
            // Mask content inherits from the mask and its ancestors where it is defined, not from the
            // element it masks.
            let paint = try paint(from: properties, inherited: inherited)
            let mask = try SVGMask(kind: kind, children: children(of: element, inherited: paint))
            if kind == .luminance {
                try SVGMaskValidator.checkLuminanceMask(mask)
            }
            masks[id] = mask
        case "title", "desc", "metadata", "style":
            break
        default:
            if element.isForeignNamespace { return }
            // Anything else in <defs> is only reachable through <use>, which is not supported, or is
            // a gradient/filter definition the renderer can't draw.
            throw Error.unsupported("<\(element.name)> definition")
        }
    }

    private func reference(_ value: String?, kind: String) throws -> String? {
        guard let value, value != "none" else { return nil }
        guard value.hasPrefix("url(#"), value.hasSuffix(")") else {
            throw Error.unsupported("\(kind) \"\(value)\"")
        }
        return String(value.dropFirst("url(#".count).dropLast())
    }

    // MARK: - Properties

    /// Presentation attributes, then the stylesheet's matching rules, then the `style` attribute, with
    /// `!important` declarations applied after all the others: the CSS cascade for the selectors the
    /// subset allows.
    private func properties(of element: SVGXMLTree.Element) -> [String: String] {
        var properties: [String: String] = [:]
        for (name, value) in element.attributes where !name.contains(":") {
            properties[Self.presentationAttributeAliases[name] ?? name] = value
        }
        let declarations = styleSheet.declarations(
            id: element.attributes["id"],
            classNames: (element.attributes["class"] ?? "").split(separator: " ").map(String.init)
        ) + SVGStyleSheet.declarations(in: element.attributes["style"] ?? "")
        for declaration in declarations.filter({ !$0.isImportant }) + declarations.filter(\.isImportant) {
            // The `animation` shorthand resets every `animation-*` longhand declared before it.
            if declaration.property == "animation" {
                properties = properties.filter { !$0.key.hasPrefix("animation-") }
            }
            properties[declaration.property] = declaration.value
        }
        return properties
    }

    /// Mixed-case attribute names, folded so CSS (lowercase) and attributes share one key.
    private static let presentationAttributeAliases = [
        "maskContentUnits": "maskcontentunits",
        "clipPathUnits": "clippathunits",
    ]

    /// Properties that change rendering in ways the renderer can't reproduce. Finding one fails the
    /// parse instead of rendering without it.
    private static let unsupportedProperties: Set<String> = [
        "filter", "marker", "marker-start", "marker-mid", "marker-end", "vector-effect", "paint-order",
        "mix-blend-mode", "isolation", "transform-origin", "transform-box", "offset-path", "offset-distance",
        "offset-rotate", "transition", "clip", "overflow", "color-interpolation", "pathLength",
        "stroke-dashadjust", "font", "font-family", "font-size",
    ]

    private func checkSupported(_ properties: [String: String], on element: SVGXMLTree.Element) throws {
        if let property = properties.keys.first(where: Self.unsupportedProperties.contains) {
            throw Error.unsupported("\(property) on <\(element.name)>")
        }
    }

    private func paint(from properties: [String: String], inherited: SVGPaint) throws -> SVGPaint {
        var paint = inherited
        if let fill = properties["fill"] {
            paint.fill = try SVGValueParser.paint(fill)
        }
        if let fillOpacity = properties["fill-opacity"] {
            paint.fillOpacity = try min(1, max(0, SVGValueParser.number(fillOpacity)))
        }
        if let rule = properties["fill-rule"] {
            paint.fillRuleEvenOdd = rule == "evenodd"
        }
        if let rule = properties["clip-rule"] {
            paint.clipRuleEvenOdd = rule == "evenodd"
        }
        if let stroke = properties["stroke"] {
            paint.stroke = try SVGValueParser.paint(stroke)
        }
        if let strokeOpacity = properties["stroke-opacity"] {
            paint.strokeOpacity = try min(1, max(0, SVGValueParser.number(strokeOpacity)))
        }
        try applyStrokeGeometry(from: properties, to: &paint)
        return paint
    }

    private func applyStrokeGeometry(from properties: [String: String], to paint: inout SVGPaint) throws {
        if let width = properties["stroke-width"] {
            paint.strokeWidth = try SVGValueParser.length(width)
        }
        if let cap = properties["stroke-linecap"] {
            guard let lineCap = SVGLineCap(rawValue: cap) else { throw Error.unsupported("stroke-linecap \(cap)") }
            paint.lineCap = lineCap
        }
        if let join = properties["stroke-linejoin"] {
            guard let lineJoin = SVGLineJoin(rawValue: join) else {
                throw Error.unsupported("stroke-linejoin \(join)")
            }
            paint.lineJoin = lineJoin
        }
        if let limit = properties["stroke-miterlimit"] {
            paint.miterLimit = try SVGValueParser.number(limit)
        }
        if let dashArray = properties["stroke-dasharray"] {
            paint.dashArray = try Self.dashes(dashArray)
        }
        if let dashOffset = properties["stroke-dashoffset"] {
            paint.dashOffset = try SVGValueParser.length(dashOffset)
        }
    }

    private static func dashes(_ value: String) throws -> [CGFloat] {
        guard value != "none" else { return [] }
        var scanner = SVGNumberScanner(value.replacingOccurrences(of: "px", with: ""))
        let dashes = try scanner.scanNumbers()
        guard !dashes.allSatisfy({ $0 == 0 }) else { return [] }
        // An odd list repeats to make it even, as in CSS.
        return dashes.count.isMultiple(of: 2) ? dashes : dashes + dashes
    }
}
