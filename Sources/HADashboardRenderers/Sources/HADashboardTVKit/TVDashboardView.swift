#if os(tvOS)
import SwiftUI

/// One view of a dashboard on a television: its sections one under the other, each the whole width
/// of the screen, so that the remote goes down through the sections and sideways through their cards.
///
/// Whoever shows it hands over the ``DashboardContext`` as an environment object, and carries out
/// what the cards ask of it.
public struct TVDashboardView<Header: View>: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.tvDashboardStrings) private var strings
    @Environment(\.tvShowsCustomCards) private var showsCustomCards

    /// The periods the energy cards of this view share.
    @StateObject private var energy = TVEnergyCollections()

    private let view: HADashboardView
    private let dashboardBackground: HADashboardBackground?
    private let title: String?
    private let theme: ResolvedTheme
    private let header: Header
    private let featuredArea: TVFeaturedArea?

    /// - Parameters:
    ///   - dashboardBackground: what is behind every view of the dashboard that has nothing of its own.
    ///   - title: what to call the page at its top. `nil` for one that needs no name.
    ///   - theme: the theme the app is drawn in, which the view's own replaces.
    ///   - featuredArea: the area to show under the home's summaries. `nil` for none.
    ///   - header: what goes above the dashboard and scrolls away with it.
    public init(
        view: HADashboardView,
        dashboardBackground: HADashboardBackground? = nil,
        title: String? = nil,
        theme: ResolvedTheme,
        featuredArea: TVFeaturedArea? = nil,
        @ViewBuilder header: () -> Header = { EmptyView() }
    ) {
        self.view = view
        self.dashboardBackground = dashboardBackground
        self.title = title
        self.theme = theme.onTelevision
        self.featuredArea = featuredArea
        self.header = header()
    }

    public var body: some View {
        ScrollView {
            // Not lazy: a lazy stack guesses the height of what it has not drawn, and the page then
            // moves under the focus as the guesses are put right.
            VStack(alignment: .leading, spacing: TVDashboardMetrics.sectionSpacing) {
                header
                    .onPage()
                if let title {
                    TVCardText(text: title)
                        .font(.system(size: 57, weight: .bold))
                        .onPage()
                }
                if let header = view.header?.card {
                    TVDashboardCardView(card: header)
                }
                if !badges.isEmpty {
                    TVDashboardBadgesView(badges: badges)
                }
                let sections = sections
                let summaries = sections.last { $0.cards.contains(where: \.isHomeSummary) }?.id
                if summaries == nil {
                    featured
                }
                ForEach(sections) { section in
                    TVDashboardSectionView(section: section)
                    if section.id == summaries {
                        featured
                    }
                }
                if !view.cards.isEmpty {
                    // A panel is its first card alone, on the whole screen.
                    TVDashboardCardsView(
                        cards: view.type == .panel ? Array(view.cards.prefix(1)) : view.cards,
                        isPanel: view.type == .panel
                    )
                }
                if hasOnlyCustomCards {
                    TVMessageCardView(title: nil, message: strings.onlyCustomCards)
                }
            }
            .padding(.horizontal, TVDashboardMetrics.horizontalMargin)
            .padding(.vertical, TVDashboardMetrics.verticalMargin)
        }
        // The focused card grows and casts a shadow past the edges of the page.
        .scrollClipDisabled()
        .modifier(TVPageBackground(background: view.background ?? dashboardBackground))
        .environment(\.tvEnergyCollections, energy)
        .dashboardTheme(named: view.theme)
        .environment(\.dashboardTheme, theme)
    }

    @ViewBuilder private var featured: some View {
        let cards = featuredArea?.cards(
            in: context.conditionContext(viewColumns: TVDashboardMetrics.viewColumns)
        ) ?? []
        if !cards.isEmpty {
            TVDashboardCardsView(cards: cards)
        }
    }

    /// Whether the page would be empty for want of the custom cards that were left out.
    private var hasOnlyCustomCards: Bool {
        let cards = (view.sections.flatMap(\.cards) + view.cards).filter { !$0.isDisabled && !$0.isHeading }
        return !cards.isEmpty
            && !cards.contains { $0.isOnTV(showsCustomCards: showsCustomCards) }
            && cards.contains { $0.isOnTV(showsCustomCards: true) }
    }

    private var badges: [HADashboardBadge] {
        view.badges.filter { !$0.isDisabled }
    }

    /// The sections. One hidden by a condition is settled when the view is laid out, as in the iOS
    /// renderer.
    private var sections: [HADashboardSection] {
        view.sectionsOnTV(
            wide: context.conditionContext(viewColumns: TVDashboardMetrics.viewColumns),
            oneColumn: context.conditionContext(viewColumns: 1),
            showsCustomCards: showsCustomCards
        )
    }
}

#Preview {
    TVDashboardView(view: TVDashboardPreviewFixtures.view, theme: .dark)
        .environmentObject(TVDashboardPreviewFixtures.context)
}
#endif
