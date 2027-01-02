#if os(tvOS)
import SwiftUI

/// Draws the states an entity went through, as a band of colours with their names where they fit.
struct TVTimelineView: View {
    @Environment(\.dashboardTheme) private var theme

    let timeline: TVGraph.Timeline
    let interval: DateInterval
    let gutter: CGFloat
    var marker: Date?

    private static let height: CGFloat = 40
    /// About how wide a letter of a state's name is.
    private static let letterWidth: CGFloat = 13

    var body: some View {
        HStack(spacing: 0) {
            Text(timeline.name)
                .font(.system(size: 23))
                .foregroundStyle(theme.color(.primaryText))
                .lineLimit(1)
                .padding(.trailing, 14)
                .frame(width: gutter, alignment: .leading)
            GeometryReader { geometry in
                ForEach(Array(timeline.stretches.enumerated()), id: \.offset) { _, stretch in
                    let start = position(of: stretch.interval.start, width: geometry.size.width)
                    let end = position(of: stretch.interval.end, width: geometry.size.width)
                    // Two stretches side by side have a gap between them, whatever their colours.
                    let width = max(end - start - 3, 2)
                    RoundedRectangle(cornerRadius: min(6, width / 2), style: .continuous)
                        .fill(stretch.color)
                        .overlay(alignment: .leading) {
                            if width > CGFloat(stretch.label.count) * Self.letterWidth + 24 {
                                Text(stretch.label)
                                    .font(.system(size: 22, weight: .medium))
                                    .foregroundStyle(stretch.color.isLight ? .black : .white)
                                    .lineLimit(1)
                                    .padding(.leading, 12)
                            }
                        }
                        .frame(width: width)
                        .offset(x: start)
                }
                if let marker {
                    Rectangle()
                        .fill(theme.marker)
                        .frame(width: 3, height: Self.height + 20)
                        .offset(x: position(of: marker, width: geometry.size.width) - 1.5, y: -10)
                }
            }
        }
        .frame(height: Self.height)
    }

    private func position(of date: Date, width: CGFloat) -> CGFloat {
        let fraction = date.timeIntervalSince(interval.start) / max(interval.duration, 1)
        return width * min(max(fraction, 0), 1)
    }
}
#endif
