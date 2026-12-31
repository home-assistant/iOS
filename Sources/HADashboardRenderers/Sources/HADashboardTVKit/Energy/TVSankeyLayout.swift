#if os(tvOS)
import Foundation

/// Where the nodes and links of a flow diagram go: sources on the left, devices on the right, every column
/// from the top.
struct TVSankeyLayout {
    struct Placed {
        let node: EnergySankey.Node
        let column: Int
        let frame: CGRect
        /// The room its name has, beside it.
        let label: CGRect
    }

    struct Ribbon {
        let source: EnergySankey.Node
        let target: EnergySankey.Node
        let start: CGPoint
        let end: CGPoint
        let thickness: CGFloat
    }

    static let nodeWidth: CGFloat = 22
    private static let gap: CGFloat = 12
    private static let labelGap: CGFloat = 14
    /// What is next to nothing can still be seen.
    private static let thinnest: CGFloat = 5

    /// The room a name needs: one line with its figure after it, or two where the columns are narrow.
    private enum Slot {
        static let line: CGFloat = 38
        static let lines: CGFloat = 60
        static let narrowColumn: CGFloat = 300
        /// What leaves a node lower than this would run through its name, which is then over it.
        static let low: CGFloat = 24
    }

    let nodes: [Placed]
    let ribbons: [Ribbon]

    /// How tall a diagram has to be for every name to be read.
    static func height(for sankey: EnergySankey, width: CGFloat, atLeast least: CGFloat) -> CGFloat {
        let slot = slot(for: sankey, width: width)
        let sources = Set(sankey.links.map(\.source))
        let tallest = sankey.columns.map { column in
            column.reduce(0) { $0 + slot + gap + (sources.contains($1.id) ? Slot.low : 0) }
        }.max() ?? 0
        return max(least, tallest + 40)
    }

    private static func slot(for sankey: EnergySankey, width: CGFloat) -> CGFloat {
        width / CGFloat(max(sankey.columns.count, 1)) < Slot.narrowColumn ? Slot.lines : Slot.line
    }

    /// The room a node takes: its own height or its name's, or both where its flow is under its name.
    private static func room(height: CGFloat, slot: CGFloat, isSource: Bool) -> CGFloat {
        isSource && height < Slot.low ? slot + height : max(height, slot)
    }

    init(_ sankey: EnergySankey, in size: CGSize) {
        guard !sankey.isEmpty, size.width > 0, size.height > 0 else {
            (nodes, self.ribbons) = ([], [])
            return
        }
        // Where the height does not leave room for two lines, one has to do.
        let wanted = Self.height(for: sankey, width: size.width, atLeast: 0)
        let slot = Self.slot(for: sankey, width: size.width) * min(size.height / wanted, 1)
        let scale = Self.scale(of: sankey, height: size.height, slot: slot)
        // The last column has as much room for its names as the others.
        let step = size.width / CGFloat(sankey.columns.count)
        let sources = Set(sankey.links.map(\.source))
        var placed: [String: Placed] = [:]
        var nodes: [Placed] = []
        for (column, items) in sankey.columns.enumerated() {
            var y: CGFloat = 0
            for node in items {
                let height = max(node.value * scale, Self.thinnest)
                let isSource = sources.contains(node.id)
                let room = Self.room(height: height, slot: slot, isSource: isSource)
                let x = step * CGFloat(column)
                let isUnderName = height < Slot.low && isSource
                let place = Placed(
                    node: node,
                    column: column,
                    frame: CGRect(
                        x: x,
                        y: y + (room - height) / (isUnderName ? 1 : 2),
                        width: Self.nodeWidth,
                        height: height
                    ),
                    label: CGRect(
                        x: x + Self.nodeWidth + Self.labelGap,
                        y: y,
                        width: max(step - Self.nodeWidth - Self.labelGap * 2, 0),
                        height: isUnderName ? room - height : room
                    )
                )
                nodes.append(place)
                placed[node.id] = place
                y += room + Self.gap
            }
        }
        self.nodes = nodes
        self.ribbons = Self.ribbons(sankey.links, placed: placed, scale: scale)
    }

    /// How many points one of the unit is: as many as leave room for every column.
    private static func scale(of sankey: EnergySankey, height: CGFloat, slot: CGFloat) -> CGFloat {
        let sources = Set(sankey.links.map(\.source))
        func fits(_ scale: CGFloat) -> Bool {
            sankey.columns.allSatisfy { column in
                let used = column.reduce(0) { used, node in
                    used + room(
                        height: max(node.value * scale, thinnest),
                        slot: slot,
                        isSource: sources.contains(node.id)
                    )
                }
                return used + gap * CGFloat(max(column.count - 1, 0)) <= height
            }
        }
        let most = sankey.columns.map { $0.reduce(0) { $0 + $1.value } }.max() ?? 0
        guard most > 0 else {
            return 0
        }
        var low: CGFloat = 0
        var high = height / most
        for _ in 0 ..< 24 {
            let middle = (low + high) / 2
            if fits(middle) {
                low = middle
            } else {
                high = middle
            }
        }
        return low
    }

    /// The links, those of a node one under the other in the order of what is at their other end, so that they
    /// do not cross where they need not.
    private static func ribbons(
        _ links: [EnergySankey.Link],
        placed: [String: Placed],
        scale: CGFloat
    ) -> [Ribbon] {
        let drawn = links.compactMap { link -> (link: EnergySankey.Link, source: Placed, target: Placed)? in
            guard let source = placed[link.source], let target = placed[link.target] else {
                return nil
            }
            return (link, source, target)
        }
        var starts: [Int: CGFloat] = [:]
        var ends: [Int: CGFloat] = [:]
        var out: [String: CGFloat] = [:]
        var into: [String: CGFloat] = [:]
        let byTarget = drawn.indices.sorted { (drawn[$0].target.frame.minY, $0) < (drawn[$1].target.frame.minY, $1) }
        for index in byTarget {
            let item = drawn[index]
            starts[index] = item.source.frame.minY + out[item.link.source, default: 0]
            out[item.link.source, default: 0] += item.link.value * scale
        }
        let bySource = drawn.indices.sorted { (drawn[$0].source.frame.minY, $0) < (drawn[$1].source.frame.minY, $1) }
        for index in bySource {
            let item = drawn[index]
            ends[index] = item.target.frame.minY + into[item.link.target, default: 0]
            into[item.link.target, default: 0] += item.link.value * scale
        }
        return drawn.indices.map { index in
            let item = drawn[index]
            return Ribbon(
                source: item.source.node,
                target: item.target.node,
                start: CGPoint(x: item.source.frame.maxX, y: starts[index] ?? 0),
                end: CGPoint(x: item.target.frame.minX, y: ends[index] ?? 0),
                thickness: max(item.link.value * scale, 1.5)
            )
        }
    }
}
#endif
