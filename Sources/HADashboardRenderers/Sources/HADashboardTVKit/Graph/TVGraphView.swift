#if os(tvOS)
import SwiftUI

/// Draws a graph: its plots one under the other, then its timelines, all on the same stretch of time.
struct TVGraphView: View {
    let graph: TVGraph
    var marker: Date?
    /// How tall each plot is. `nil` to share the room there is.
    var plotHeight: CGFloat?
    var showsLegend = true
    var lineWidth: CGFloat = 4
    var tickCount = 4

    /// Room for the values, and for a name where there are timelines.
    private var gutter: CGFloat {
        graph.timelines.isEmpty ? 84 : 200
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            ForEach(graph.plots) { plot in
                TVPlotView(
                    plot: plot,
                    interval: graph.interval,
                    gutter: gutter,
                    marker: marker,
                    lineWidth: lineWidth,
                    tickCount: tickCount
                )
                .frame(height: plotHeight)
                if showsLegend, !plot.legend.isEmpty {
                    TVGraphLegend(items: plot.legend, isLine: plot.kind == .steps || plot.kind == .lines)
                }
            }
            ForEach(graph.timelines) { timeline in
                TVTimelineView(timeline: timeline, interval: graph.interval, gutter: gutter, marker: marker)
            }
            if graph.plots.isEmpty {
                TVTimeAxisView(interval: graph.interval, tickCount: tickCount)
                    .padding(.leading, gutter)
            }
        }
    }
}
#endif
