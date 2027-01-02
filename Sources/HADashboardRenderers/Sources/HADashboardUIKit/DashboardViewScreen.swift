import SwiftUI

/// One view of a dashboard, scrolling: the app's side of the frontend's `hui-view`.
public struct DashboardViewScreen: View {
    @Environment(\.dashboardIsObscured) private var isObscured
    @Environment(\.dashboardStatusMessage) private var statusMessage
    @EnvironmentObject private var context: DashboardContext

    let view: HADashboardView
    /// What the dashboard has behind its views, for one that says nothing about it.
    let dashboardBackground: HADashboardBackground?

    public init(view: HADashboardView, dashboardBackground: HADashboardBackground? = nil) {
        self.view = view
        self.dashboardBackground = dashboardBackground
    }

    public var body: some View {
        // A view can name a theme of its own, in place of the dashboard's.
        screen
            .dashboardTheme(view.theme)
    }

    private var screen: some View {
        GeometryReader { proxy in
            // Without a bar, and only this one: a card that scrolls keeps its own.
            ScrollView(showsIndicators: false) {
                Group {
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
                    case .masonry, .unknown:
                        // What the frontend shows for a view that names no layout, too.
                        DashboardMasonryView(view: view, width: proxy.size.width)
                    case .sidebar:
                        DashboardSidebarView(view: view, width: proxy.size.width)
                    }
                }
                // What is drawn was saved from the last launch, and the server has yet to answer: it is
                // drawn without colour until it does. Nothing is put above the content to say so, which
                // would move the grid when it went: whoever shows the dashboard says it in its bar.
                // This is on what scrolls, not on the scroll view: around it, the system draws the
                // bar above with a background of its own.
                .saturation(Self.saturation(whileWaitingFor: statusMessage))
                .opacity(Self.opacity(whileWaitingFor: statusMessage))
                .animation(.easeInOut(duration: Self.colourDuration), value: statusMessage == nil)
                // What is drawn is not the home as it is now: a tap on it opens nothing and
                // changes nothing, and is felt as one that could not. The view still scrolls.
                .overlay {
                    if !Self.allowsTaps(whileWaitingFor: statusMessage) {
                        Color.clear
                            .contentShape(Rectangle())
                            .onTapGesture {
                                context.feedback(.failure)
                            }
                            .accessibilityHidden(true)
                    }
                }
                .haPageBackgroundContent()
            }
        }
        .haThemedText()
        .dashboardPageBackground(view.background ?? dashboardBackground, context: context)
        .haThemedNavigationTitle()
        .accessibilityHidden(isObscured)
    }

    /// How much of its colour a view is drawn with: none while it waits for the server, all of it
    /// once the server has answered.
    static func saturation(whileWaitingFor statusMessage: String?) -> Double {
        statusMessage == nil ? 1 : 0
    }

    /// Whether a tap on the view does what it would: not while its server has yet to answer, when
    /// what would be tapped is what the home was, not what it is.
    static func allowsTaps(whileWaitingFor statusMessage: String?) -> Bool {
        statusMessage == nil
    }

    /// How much of itself a view shows: faded a little while its server has yet to answer, so that
    /// what is drawn reads as not being the home as it is now.
    static func opacity(whileWaitingFor statusMessage: String?) -> Double {
        statusMessage == nil ? 1 : waitingOpacity
    }

    private static let waitingOpacity = 0.8
    /// How long the colours take to come back once the server has answered.
    private static let colourDuration: TimeInterval = 0.35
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
