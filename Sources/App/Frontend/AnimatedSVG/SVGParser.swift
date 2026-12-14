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
        let properties = try properties(of: root)
        try checkSupported(properties, on: root)
        let rootNode = try SVGNode(
            id: root.attributes["id"],
            content: .group(children(of: root, inherited: paint(from: properties, inherited: SVGPaint())))
        )
        return SVGDocument(viewBox: viewBox, root: rootNode, masks: masks)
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

    private func node(from element: SVGXMLTree.Element, inherited: SVGPaint) throws -> SVGNode? {
        if try registersWithoutRendering(element) {
            return nil
        }
        guard element.name == "g" || Self.shapeElements.contains(element.name) else {
            throw Error.unsupported("<\(element.name)> element")
        }

        let properties = try properties(of: element)
        try checkSupported(properties, on: element)
        if properties["display"] == "none" {
            return nil
        }
        if let visibility = properties["visibility"], visibility != "visible" {
            throw Error.unsupported("visibility \(visibility)")
        }

        let paint = try paint(from: properties, inherited: inherited)
        var node = try SVGNode(content: content(of: element, paint: paint))
        node.id = element.attributes["id"]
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
    private func registersWithoutRendering(_ element: SVGXMLTree.Element) throws -> Bool {
        if Self.ignoredElements.contains(element.name) || element.isForeignNamespace {
            return true
        }
        switch element.name {
        case "defs":
            for child in element.children {
                try registerDefinition(child)
            }
            return true
        case "mask", "clipPath":
            try registerDefinition(element)
            return true
        default:
            return false
        }
    }

    private func content(of element: SVGXMLTree.Element, paint: SVGPaint) throws -> SVGNode.Content {
        if element.name == "g" {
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

    private func registerDefinition(_ element: SVGXMLTree.Element) throws {
        switch element.name {
        case "mask", "clipPath":
            guard let id = element.attributes["id"] else { return }
            let properties = try properties(of: element)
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
            // Mask content does not inherit paint from where the mask is defined in the tree.
            masks[id] = try SVGMask(kind: kind, children: children(of: element, inherited: SVGPaint()))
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

    /// Presentation attributes, then `.class` rules, then `#id` rules, then the `style` attribute:
    /// the CSS cascade for the selectors the subset allows.
    private func properties(of element: SVGXMLTree.Element) throws -> [String: String] {
        var properties: [String: String] = [:]
        for (name, value) in element.attributes where !name.contains(":") {
            properties[Self.presentationAttributeAliases[name] ?? name] = value
        }
        for className in (element.attributes["class"] ?? "").split(separator: " ") {
            for (property, value) in styleSheet.classRules[String(className)] ?? [] {
                properties[property] = value
            }
        }
        if let id = element.attributes["id"] {
            for (property, value) in styleSheet.idRules[id] ?? [] {
                properties[property] = value
            }
        }
        for (property, value) in SVGStyleSheet.declarations(in: element.attributes["style"] ?? "") {
            properties[property] = value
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
        if let fillOpacity = properties["fill-opacity"], let fill = paint.fill {
            paint.fill = try fill.copy(alpha: fill.alpha * SVGValueParser.number(fillOpacity))
        }
        if let rule = properties["fill-rule"] ?? properties["clip-rule"] {
            paint.fillRuleEvenOdd = rule == "evenodd"
        }
        if let stroke = properties["stroke"] {
            paint.stroke = try SVGValueParser.paint(stroke)
        }
        if let strokeOpacity = properties["stroke-opacity"], let stroke = paint.stroke {
            paint.stroke = try stroke.copy(alpha: stroke.alpha * SVGValueParser.number(strokeOpacity))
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

/// Geometry of the basic shapes, as a path in the element's user space.
enum SVGShapeGeometry {
    static func path(for element: SVGXMLTree.Element) throws -> CGPath {
        /// A missing geometry attribute is 0, as in SVG.
        func value(_ name: String) throws -> CGFloat {
            try element.attributes[name].map(SVGValueParser.length) ?? 0
        }

        switch element.name {
        case "path":
            return try SVGPathParser.path(from: element.attributes["d"] ?? "")
        case "rect":
            let rect = try CGRect(x: value("x"), y: value("y"), width: value("width"), height: value("height"))
            var rx = try element.attributes["rx"].map(SVGValueParser.length)
            var ry = try element.attributes["ry"].map(SVGValueParser.length)
            rx = rx ?? ry
            ry = ry ?? rx
            let cornerWidth = min(rx ?? 0, rect.width / 2)
            let cornerHeight = min(ry ?? 0, rect.height / 2)
            guard cornerWidth > 0, cornerHeight > 0 else { return CGPath(rect: rect, transform: nil) }
            return CGPath(roundedRect: rect, cornerWidth: cornerWidth, cornerHeight: cornerHeight, transform: nil)
        case "circle":
            let radius = try value("r")
            return try CGPath(
                ellipseIn: CGRect(
                    x: value("cx") - radius,
                    y: value("cy") - radius,
                    width: 2 * radius,
                    height: 2 * radius
                ),
                transform: nil
            )
        case "ellipse":
            let rx = try value("rx")
            let ry = try value("ry")
            return try CGPath(
                ellipseIn: CGRect(x: value("cx") - rx, y: value("cy") - ry, width: 2 * rx, height: 2 * ry),
                transform: nil
            )
        case "line":
            let path = CGMutablePath()
            try path.move(to: CGPoint(x: value("x1"), y: value("y1")))
            try path.addLine(to: CGPoint(x: value("x2"), y: value("y2")))
            return path
        default:
            // `polyline` or `polygon`: the parser only asks for the shapes in `shapeElements`.
            var scanner = SVGNumberScanner(element.attributes["points"] ?? "")
            let numbers = try scanner.scanNumbers()
            let points = stride(from: 0, to: numbers.count - 1, by: 2).map {
                CGPoint(x: numbers[$0], y: numbers[$0 + 1])
            }
            let path = CGMutablePath()
            path.addLines(between: points)
            if element.name == "polygon" {
                path.closeSubpath()
            }
            return path
        }
    }
}

/// A minimal DOM: `XMLParser` events folded into a tree, keeping only what the parser reads.
enum SVGXMLTree {
    final class Element {
        let name: String
        let attributes: [String: String]
        var children: [Element] = []
        var text = ""

        init(name: String, attributes: [String: String]) {
            self.name = name
            self.attributes = attributes
        }

        /// Editor metadata such as `sodipodi:namedview`, which never renders.
        var isForeignNamespace: Bool { name.contains(":") }

        func descendants(named name: String) -> [Element] {
            children.flatMap { ($0.name == name ? [$0] : []) + $0.descendants(named: name) }
        }
    }

    static func parse(_ data: Data) throws -> Element {
        let builder = Builder()
        let parser = XMLParser(data: data)
        parser.delegate = builder
        guard parser.parse(), let root = builder.root else {
            let reason = parser.parserError?.localizedDescription ?? "empty document"
            throw SVGParser.Error.invalid("XML: \(reason)")
        }
        return root
    }

    private final class Builder: NSObject, XMLParserDelegate {
        var root: Element?
        private var stack: [Element] = []

        func parser(
            _ parser: XMLParser,
            didStartElement elementName: String,
            namespaceURI: String?,
            qualifiedName qName: String?,
            attributes attributeDict: [String: String] = [:]
        ) {
            let element = Element(name: elementName, attributes: attributeDict)
            if let parent = stack.last {
                parent.children.append(element)
            } else {
                root = element
            }
            stack.append(element)
        }

        func parser(
            _ parser: XMLParser,
            didEndElement elementName: String,
            namespaceURI: String?,
            qualifiedName qName: String?
        ) {
            stack.removeLast()
        }

        func parser(_ parser: XMLParser, foundCharacters string: String) {
            stack.last?.text += string
        }

        func parser(_ parser: XMLParser, foundCDATA CDATABlock: Data) {
            stack.last?.text += String(decoding: CDATABlock, as: UTF8.self)
        }
    }
}
