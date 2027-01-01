#if os(tvOS)
import SwiftUI

/// The card of every graph: the graph itself, which selecting opens over the whole screen, where its
/// values can be read.
struct TVGraphCard: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @State private var graph: TVGraph?
    @State private var isOpen = false

    let title: String?
    /// The range the card itself shows.
    let range: TVGraphRange
    /// The ranges it can be opened on.
    let ranges: [TVGraphRange]
    let refreshInterval: Duration
    let loadingText: String
    let emptyText: String
    /// Reads the graph over a range.
    let load: @MainActor (TVGraphRange) async -> TVGraph

    var body: some View {
        Button {
            isOpen = true
        } label: {
            VStack(alignment: .leading, spacing: 18) {
                if let title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                        .lineLimit(1)
                }
                content
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(TVCardButtonStyle(focus: .border))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
        .task(id: range) {
            while !Task.isCancelled {
                let loaded = await load(range)
                guard !Task.isCancelled else {
                    return
                }
                graph = loaded
                try? await Task.sleep(for: refreshInterval)
            }
        }
        .fullScreenCover(isPresented: $isOpen) {
            TVGraphDetailsView(
                title: title ?? names,
                range: range,
                ranges: TVGraphRange.offered(ranges, own: range),
                emptyText: emptyText,
                initial: graph,
                load: load
            )
            .environmentObject(context)
            .environment(\.dashboardTheme, theme)
        }
    }

    @ViewBuilder private var content: some View {
        if let graph, !graph.isEmpty {
            TVGraphView(graph: graph, plotHeight: graph.plots.count > 1 ? 200 : 300)
        } else {
            TVCardText(text: graph == nil ? loadingText : emptyText, isSecondary: true)
                .font(.system(size: 27))
                .frame(maxWidth: .infinity, minHeight: 120)
        }
    }

    private var names: String {
        guard let graph else {
            return ""
        }
        return (graph.plots.flatMap(\.series).map(\.name) + graph.timelines.map(\.name)).joined(separator: ", ")
    }

    private var accessibilityLabel: String {
        let values = graph?.plots.flatMap(\.legend).map { [$0.name, $0.value].compactMap { $0 }.joined(separator: " ") }
        return ([title].compactMap { $0 } + (values ?? [])).joined(separator: ", ")
    }
}
#endif
