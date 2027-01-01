#if os(watchOS)
import HADashboardKit
import SwiftUI

/// One view of a dashboard on a watch: its sections one under the other, for the crown to go through.
///
/// Whoever shows it hands over the ``DashboardContext`` as an environment object, carries out what the
/// cards ask of it, and says which pages there are with ``WatchDashboardNavigation``.
public struct WatchDashboardView<Header: View, Footer: View>: View {
    @EnvironmentObject private var context: DashboardContext
    private let view: HADashboardView
    private let theme: ResolvedTheme
    private let header: Header
    private let footer: Footer

    /// - Parameters:
    ///   - theme: the theme the app is drawn in, which the view's own replaces.
    ///   - header: what goes above the dashboard and scrolls away with it.
    ///   - footer: what goes below it.
    public init(
        view: HADashboardView,
        theme: ResolvedTheme = .dark,
        @ViewBuilder header: () -> Header = { EmptyView() },
        @ViewBuilder footer: () -> Footer = { EmptyView() }
    ) {
        self.view = view
        self.theme = theme
        self.header = header()
        self.footer = footer()
    }

    public var body: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: WatchDashboardMetrics.sectionSpacing) {
                header
                Group {
                    if !badges.isEmpty {
                        WatchDashboardBadgesView(badges: badges)
                    }
                    if view.cards.contains(where: { !$0.isDisabled && $0.isOnWatch }) {
                        WatchDashboardCardsView(cards: view.cards)
                    }
                    ForEach(sections) { section in
                        WatchDashboardSectionView(section: section)
                    }
                }
                .modifier(WatchDashboardWaitingModifier())
                footer
            }
        }
        .dashboardTheme(named: view.theme)
        .environment(\.dashboardTheme, theme)
    }

    private var badges: [HADashboardBadge] {
        view.badges.filter { !$0.isDisabled }
    }

    private var sections: [HADashboardSection] {
        let conditions = context.conditionContext(viewColumns: WatchDashboardMetrics.viewColumns)
        return view.sections.filter { $0.visibility.areMet(in: conditions) && $0.hasCardsOnWatch }
    }
}

public extension HADashboardView {
    /// Whether there is anything of the view to show on a watch.
    var hasContentOnWatch: Bool {
        cards.contains { !$0.isDisabled && $0.isOnWatch } || sections.contains(where: \.hasCardsOnWatch)
            || badges.contains { !$0.isDisabled }
    }
}

#Preview {
    WatchDashboardView(view: WatchDashboardPreviewFixtures.view)
        .environmentObject(WatchDashboardPreviewFixtures.context)
}
#endif
