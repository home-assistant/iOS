import SwiftUI

/// One view of a dashboard, scrolling: the app's side of the frontend's `hui-view`.
public struct DashboardViewScreen: View {
    @Environment(\.dashboardIsObscured) private var isObscured
    @Environment(\.dashboardStatusMessage) private var statusMessage

    let view: HADashboardView

    public init(view: HADashboardView) {
        self.view = view
    }

    /// The widest a column of cards grows in the layouts that have a single one.
    private static let maximumColumnWidth = HADashboardColumns.maximumColumnWidth

    public var body: some View {
        // A view can name a theme of its own, in place of the dashboard's.
        screen
            .dashboardTheme(view.theme)
    }

    private var screen: some View {
        GeometryReader { proxy in
            ScrollView {
                if let statusMessage {
                    // What is drawn was saved from the last launch, and the server has yet to answer.
                    HAStatusLine(statusMessage)
                        .padding(.top, DesignSystem.Spaces.one)
                }
                switch view.type {
                case .sections:
                    DashboardSectionsView(view: view, width: proxy.size.width)
                case .panel where view.cards.first?.framesAWebPage == true:
                    // A web page with the view to itself fills it edge to edge, as it does in
                    // the frontend's panel view, and scrolls on its own.
                    ForEach(view.cards.prefix(1)) { card in
                        DashboardCardView(card: card)
                            .environment(\.haCardFillsHeight, true)
                            .frame(height: proxy.size.height)
                    }
                case .panel:
                    // One card with the view to itself. An empty state sits in the middle of it.
                    VStack(spacing: DesignSystem.Spaces.one) {
                        ForEach(view.cards.prefix(1)) { card in
                            DashboardCardView(card: card)
                                .dashboardTapSource(id: "card/\(card.id)")
                        }
                    }
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxWidth: .infinity, minHeight: proxy.size.height)
                case .masonry, .sidebar, .unknown:
                    // The layouts that flow cards into columns by their size have no native
                    // counterpart yet; their cards are stacked in one column, in order.
                    VStack(spacing: DesignSystem.Spaces.one) {
                        DashboardViewHeaderView(view: view)
                        ForEach(view.cards) { card in
                            DashboardCardView(card: card)
                                .dashboardTapSource(id: "card/\(card.id)")
                        }
                    }
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxWidth: Self.maximumColumnWidth)
                    .frame(maxWidth: .infinity)
                }
            }
        }
        .background(FrontendColors.primaryBackgroundColor.color.ignoresSafeArea())
        .accessibilityHidden(isObscured)
    }
}

#Preview("Overview") {
    NavigationStack {
        DashboardViewScreen(view: DashboardPreviewFixtures.overview)
            .navigationTitle("Home")
            .navigationBarTitleDisplayMode(.inline)
    }
    .environmentObject(DashboardPreviewFixtures.context)
}

#Preview("Area") {
    NavigationStack {
        DashboardViewScreen(view: DashboardPreviewFixtures.view(atPath: "areas-living_room"))
            .navigationTitle("Living room")
            .navigationBarTitleDisplayMode(.inline)
    }
    .environmentObject(DashboardPreviewFixtures.context)
}

#Preview("Empty area") {
    NavigationStack {
        DashboardViewScreen(view: DashboardPreviewFixtures.view(atPath: "areas-attic"))
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
