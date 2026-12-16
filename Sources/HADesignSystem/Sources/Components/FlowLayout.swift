import SwiftUI

/// Lays out children like words in a paragraph: one after another on a line, wrapping to a new
/// line when the available width runs out. Used for pill/chip collections.
///
/// Frontend counterpart: none — this is `flex-wrap: wrap`, which the frontend gets from CSS and
/// SwiftUI has to be told.
public struct FlowLayout: Layout {
    public var spacing: CGFloat
    /// Whether each row sits in the middle of the width rather than at its leading edge.
    public var centersRows: Bool

    public init(spacing: CGFloat = DesignSystem.Spaces.one, centersRows: Bool = false) {
        self.spacing = spacing
        self.centersRows = centersRows
    }

    public func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        let maxWidth = proposal.width ?? .infinity
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var widestRow: CGFloat = 0
        for subview in subviews {
            let size = measure(subview, maxWidth: maxWidth)
            if x > 0, x + size.width > maxWidth {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            x += size.width + spacing
            rowHeight = max(rowHeight, size.height)
            widestRow = max(widestRow, x - spacing)
        }
        return CGSize(width: maxWidth.isFinite ? maxWidth : widestRow, height: y + rowHeight)
    }

    public func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        // Rows first, so that each can be placed knowing how wide it came out.
        var rows: [[(subview: LayoutSubview, size: CGSize)]] = [[]]
        var x: CGFloat = 0
        for subview in subviews {
            let size = measure(subview, maxWidth: bounds.width)
            if x > 0, x + size.width > bounds.width {
                rows.append([])
                x = 0
            }
            rows[rows.count - 1].append((subview, size))
            x += size.width + spacing
        }

        var y = bounds.minY
        for row in rows {
            let rowWidth = row.reduce(0) { $0 + $1.size.width } + CGFloat(max(row.count - 1, 0)) * spacing
            var x = bounds.minX + (centersRows ? max((bounds.width - rowWidth) / 2, 0) : 0)
            for item in row {
                item.subview.place(
                    at: CGPoint(x: x, y: y),
                    anchor: .topLeading,
                    proposal: ProposedViewSize(width: item.size.width, height: item.size.height)
                )
                x += item.size.width + spacing
            }
            y += (row.map(\.size.height).max() ?? 0) + spacing
        }
    }

    /// A child's size, capped to the available width so an over-long child truncates instead of
    /// overflowing the row.
    private func measure(_ subview: LayoutSubview, maxWidth: CGFloat) -> CGSize {
        let ideal = subview.sizeThatFits(.unspecified)
        guard ideal.width > maxWidth, maxWidth.isFinite else { return ideal }
        return subview.sizeThatFits(ProposedViewSize(width: maxWidth, height: nil))
    }
}

#Preview {
    FlowLayout {
        ForEach(["one", "two words", "a much longer chip", "tiny", "wrap me around"], id: \.self) { label in
            Text(verbatim: label)
                .padding(.horizontal, 12)
                .padding(.vertical, 4)
                .background(Capsule().fill(Color.gray.opacity(0.2)))
        }
    }
    .padding()
}
