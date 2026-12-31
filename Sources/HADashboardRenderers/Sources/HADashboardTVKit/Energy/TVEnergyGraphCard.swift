#if os(tvOS)
import SwiftUI

/// The card of an energy graph, which selecting opens over the whole screen, where its values can be read.
struct TVEnergyGraphCard: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @State private var isOpen = false
    @State private var width: CGFloat = 0

    let content: TVEnergyGraphContent

    /// Of no use to a graph whose period is the page's.
    private static let range = TVGraphRange(hours: 0)
    /// A card under this is a third of the screen, where the times have no room beside each other.
    private static let narrow: CGFloat = 700

    var body: some View {
        let graph = content.graph
        Button {
            isOpen = !graph.isEmpty
        } label: {
            VStack(alignment: .leading, spacing: 18) {
                HStack(alignment: .firstTextBaseline, spacing: 20) {
                    if let title = content.title, !title.isEmpty {
                        TVCardText(text: title)
                            .font(.system(size: 31, weight: .semibold))
                    }
                    Spacer(minLength: 0)
                    if let unit = graph.plots.first?.unit {
                        TVCardText(text: unit, isSecondary: true)
                            .font(.system(size: 25))
                    }
                }
                .lineLimit(1)
                if graph.isEmpty {
                    TVCardText(text: content.emptyText, isSecondary: true)
                        .font(.system(size: 27))
                        .frame(maxWidth: .infinity, minHeight: 120)
                } else {
                    TVGraphView(graph: graph, plotHeight: 300, tickCount: width < Self.narrow ? 2 : 4)
                }
                if let summary = content.summary {
                    TVCardText(text: summary, isSecondary: true)
                        .font(.system(size: 25))
                }
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
            .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
        }
        .buttonStyle(TVCardButtonStyle(focus: .border))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
        .fullScreenCover(isPresented: $isOpen) {
            TVGraphDetailsView(
                title: content.title ?? graph.plots.flatMap(\.series).map(\.name).joined(separator: ", "),
                range: Self.range,
                ranges: [],
                emptyText: content.emptyText,
                initial: graph,
                load: { _ in graph }
            )
            .environmentObject(context)
            .environment(\.dashboardTheme, theme)
        }
    }

    private var accessibilityLabel: String {
        let legend = content.graph.plots.flatMap(\.legend).map {
            [$0.name, $0.value].compactMap { $0 }.joined(separator: " ")
        }
        return ([content.title, content.summary].compactMap { $0 } + legend).joined(separator: ", ")
    }
}
#endif
