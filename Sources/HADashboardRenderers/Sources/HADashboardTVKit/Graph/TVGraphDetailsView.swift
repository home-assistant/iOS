#if os(tvOS)
import SwiftUI

/// A graph over the whole screen. Left and right move a line through time, and the values at that
/// moment are written large above it; up goes to the stretches of time it can show.
struct TVGraphDetailsView: View {
    private enum Stop: Hashable {
        case graph
        case range(TVGraphRange)
    }

    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @FocusState private var focus: Stop?
    @State private var graph: TVGraph?
    @State private var range: TVGraphRange
    /// The moment being read. `nil` for the latest.
    @State private var marker: Date?

    private let title: String
    private let ranges: [TVGraphRange]
    private let emptyText: String
    private let load: @MainActor (TVGraphRange) async -> TVGraph
    /// The range the graph is of, which need not be read again.
    @State private var readRange: TVGraphRange

    init(
        title: String,
        range: TVGraphRange,
        ranges: [TVGraphRange],
        emptyText: String,
        initial: TVGraph?,
        load: @escaping @MainActor (TVGraphRange) async -> TVGraph
    ) {
        self.title = title
        self.ranges = ranges
        self.emptyText = emptyText
        self.load = load
        self._readRange = State(initialValue: range)
        self._range = State(initialValue: range)
        self._graph = State(initialValue: initial)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 34) {
            header
            if let graph, !graph.isEmpty {
                readings(graph)
                TVGraphView(
                    graph: graph,
                    marker: marker ?? graph.start,
                    showsLegend: false,
                    lineWidth: 5,
                    tickCount: 6
                )
                .frame(maxHeight: .infinity)
                .contentShape(Rectangle())
                .focusable()
                .focused($focus, equals: .graph)
                .onMoveCommand(perform: move)
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(title)
            } else {
                Group {
                    if graph == nil {
                        ProgressView()
                    } else {
                        TVCardText(text: emptyText, isSecondary: true)
                            .font(.system(size: 31))
                    }
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
        .padding(.vertical, TVDashboardMetrics.verticalMargin)
        .background { TVDashboardBackground() }
        .defaultFocus($focus, .graph)
        .task(id: range) {
            if range == readRange, graph != nil {
                return
            }
            let asked = range
            let loaded = await load(asked)
            guard !Task.isCancelled, asked == range else {
                return
            }
            graph = loaded
            readRange = asked
            marker = nil
        }
    }

    private var header: some View {
        HStack(alignment: .top, spacing: 40) {
            VStack(alignment: .leading, spacing: 6) {
                TVCardText(text: title)
                    .font(.system(size: 38, weight: .semibold))
                    .lineLimit(1)
                TVCardText(text: moment, isSecondary: true)
                    .font(.system(size: 29).monospacedDigit())
            }
            Spacer(minLength: 0)
            HStack(spacing: 20) {
                ForEach(ranges) { option in
                    TVPill(title: option.title(locale: context.presenter.language), isSelected: option == range) {
                        range = option
                    }
                    .focused($focus, equals: .range(option))
                }
            }
            .focusSection()
        }
    }

    private func readings(_ graph: TVGraph) -> some View {
        let date = marker ?? graph.start
        return TVFlowLayout(spacing: 60, lineSpacing: 20) {
            ForEach(graph.plots) { plot in
                ForEach(plot.series) { series in
                    TVGraphReading(
                        name: series.name,
                        color: series.color,
                        value: series.value(at: date, kind: plot.kind).map { text($0, of: plot) }
                    )
                }
            }
            ForEach(graph.timelines) { timeline in
                TVGraphReading(name: timeline.name, color: nil, value: timeline.label(at: date))
            }
        }
    }

    private func text(_ value: Double, of plot: TVGraph.Plot) -> String {
        let number = context.presenter.format(value, fractionDigits: plot.fractionDigits)
        guard let unit = plot.unit else {
            return number
        }
        return unit == "%" ? "\(number)%" : "\(number) \(unit)"
    }

    private var moment: String {
        guard let graph else {
            return ""
        }
        let date = marker ?? graph.start
        return TVGraphMoment.text(date, step: graph.step, presenter: context.presenter)
    }

    private func move(_ direction: MoveCommandDirection) {
        guard let graph else {
            return
        }
        switch direction {
        case .left: marker = graph.moment(marker ?? graph.start, movedBy: -1)
        case .right: marker = graph.moment(marker ?? graph.start, movedBy: 1)
        // The energy cards have one period for all of them, and none to go up to.
        case .up where !ranges.isEmpty: focus = .range(range)
        case .up: break
        case .down: break
        @unknown default: break
        }
    }
}
#endif
