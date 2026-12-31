#if os(tvOS)
import SwiftUI

/// The card of a flow diagram, which selecting opens over the whole screen.
struct TVEnergySankeyCard: View {
    @Environment(\.dashboardTheme) private var theme
    @State private var isOpen = false
    @State private var width: CGFloat = 0

    let content: TVSankeyContent

    private static let height: CGFloat = 300

    var body: some View {
        let isEmpty = content.sankey.isEmpty
        Button {
            isOpen = !isEmpty
        } label: {
            VStack(alignment: .leading, spacing: 18) {
                if let title = content.title, !title.isEmpty {
                    TVCardText(text: title)
                        .font(.system(size: 31, weight: .semibold))
                        .lineLimit(1)
                }
                if isEmpty {
                    TVCardText(text: content.emptyText, isSecondary: true)
                        .font(.system(size: 27))
                        .frame(maxWidth: .infinity, minHeight: 120)
                } else {
                    TVSankeyView(content: content)
                        .frame(height: TVSankeyLayout.height(for: content.sankey, width: width, atLeast: Self.height))
                        .onGeometryChange(for: CGFloat.self) { $0.size.width } action: { width = $0 }
                }
            }
            .padding(28)
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .buttonStyle(TVCardButtonStyle(focus: .border))
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(accessibilityLabel)
        .accessibilityAddTraits(.isButton)
        .fullScreenCover(isPresented: $isOpen) {
            opened
                .environment(\.dashboardTheme, theme)
        }
    }

    private var opened: some View {
        VStack(alignment: .leading, spacing: 34) {
            if let title = content.title, !title.isEmpty {
                TVCardText(text: title)
                    .font(.system(size: 38, weight: .semibold))
            }
            TVSankeyView(content: content, fontSize: 28)
                .frame(maxHeight: .infinity)
                // The remote is somewhere, so that its Menu button closes this and not the app.
                .focusable()
                .accessibilityElement(children: .ignore)
                .accessibilityLabel(accessibilityLabel)
        }
        .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
        .padding(.vertical, TVDashboardMetrics.verticalMargin)
        .background { TVDashboardBackground() }
    }

    private var accessibilityLabel: String {
        let nodes = content.sankey.columns.joined().map { "\(content.name($0)) \(content.value($0.value))" }
        return ([content.title].compactMap { $0 } + nodes).joined(separator: ", ")
    }
}

/// The flow diagrams of this moment, which change as the live meters do.
struct TVEnergyLiveSankeyCard: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvDashboardStrings) private var strings
    @ObservedObject private var states: DashboardStateStore

    private let card: HADashboardEnergyCard

    init(card: HADashboardEnergyCard, states: DashboardStateStore) {
        self.card = card
        self.states = states
    }

    var body: some View {
        TVEnergySankeyCard(content: TVSankeyContent(
            card: card,
            states: states,
            context: context,
            writer: TVEnergyWriter(context: context, metadata: [:], strings: strings.energy)
        ))
    }
}
#endif
