import Shared
import SwiftUI

/// The views of a dashboard side by side, to swipe between: what the row of tabs picks from, one
/// page each.
///
/// The page on screen follows the view the app is on, and a swipe that ends on another page asks
/// for its view.
struct NativeDashboardPager<Page: View>: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTransitionNamespace) private var transitionNamespace

    let router: NativeHomeRouter
    let views: [HADashboardView]
    /// The `id` of the view the app is on.
    let selection: String
    /// What the dashboard has behind its views, for one that says nothing about it.
    let dashboardBackground: HADashboardBackground?
    let onSelect: (String) -> Void
    /// How long the app has to go where a swipe went.
    private let patience: Duration
    private let page: (HADashboardView) -> Page

    /// The page on screen, which a swipe changes before the app has moved to its view.
    @State private var shown: String
    /// The view a swipe asked for, until the app is on it.
    @State private var requested: String?
    @State private var sources: NativeDashboardPageSources

    init(
        router: NativeHomeRouter,
        views: [HADashboardView],
        selection: String,
        dashboardBackground: HADashboardBackground?,
        patience: Duration = .seconds(1),
        onSelect: @escaping (String) -> Void,
        @ViewBuilder page: @escaping (HADashboardView) -> Page
    ) {
        self.router = router
        self.views = views
        self.selection = selection
        self.dashboardBackground = dashboardBackground
        self.patience = patience
        self.onSelect = onSelect
        self.page = page
        _shown = State(initialValue: selection)
        _sources = State(initialValue: NativeDashboardPageSources(shown: selection))
    }

    var body: some View {
        let shownView = views.first { $0.id == shown }
        GeometryReader { proxy in
            TabView(selection: $shown) {
                ForEach(views) { view in
                    NativeDashboardPagerItem(viewId: view.id, sources: sources, page: page(view))
                        // The pages reach under the bars, where they are given no safe area.
                        .modifier(SafeArea(insets: proxy.safeAreaInsets))
                        .background(NativeDashboardPagerSafeArea())
                        .tag(view.id)
                }
            }
            .tabViewStyle(.page(indexDisplayMode: .never))
            .ignoresSafeArea()
        }
        // The bars blur into what is behind the pages, which also shows when the first or the last
        // page is pulled further.
        .background {
            Color.clear
                .dashboardPageBackground(shownView?.background ?? dashboardBackground, context: context)
                .dashboardTheme(shownView?.theme)
        }
        .onAppear {
            if let transitionNamespace {
                router.pageSources[transitionNamespace] = sources
            }
        }
        .onDisappear {
            // Another pager may have taken its place already.
            if let transitionNamespace, router.pageSources[transitionNamespace] === sources {
                router.pageSources[transitionNamespace] = nil
            }
        }
        .onChange(of: shown) { viewId in
            sources.shown = viewId
            // Back on the page the app is on, it still has to be told when it is on its way elsewhere.
            guard viewId != requested ?? selection else {
                return
            }
            requested = viewId
            onSelect(viewId)
        }
        .onChange(of: selection) { viewId in
            if viewId == requested {
                requested = nil
            }
            // On its way to where the last swipe went, the app can pass by the ones before it.
            if requested == nil {
                turn(to: viewId)
            }
        }
        // An app that does not go where a swipe went has the page follow it after all.
        .task(id: requested) {
            guard requested != nil else {
                return
            }
            try? await Task.sleep(for: patience)
            guard !Task.isCancelled else {
                return
            }
            requested = nil
        }
        .onChange(of: requested) { viewId in
            if viewId == nil {
                turn(to: selection)
            }
        }
    }

    /// Shows the page of the view the app is on. Picked from the tabs rather than swiped to, it is
    /// there at once.
    private func turn(to viewId: String) {
        guard viewId != shown else {
            return
        }
        var transaction = Transaction()
        transaction.disablesAnimations = true
        withTransaction(transaction) {
            shown = viewId
        }
    }

    /// Gives a page that is drawn under the bars the room they take.
    private struct SafeArea: ViewModifier {
        let insets: EdgeInsets

        func body(content: Content) -> some View {
            content
                .safeAreaInset(edge: .top, spacing: .zero) { Color.clear.frame(height: insets.top) }
                .safeAreaInset(edge: .bottom, spacing: .zero) { Color.clear.frame(height: insets.bottom) }
                .safeAreaInset(edge: .leading, spacing: .zero) { Color.clear.frame(width: insets.leading) }
                .safeAreaInset(edge: .trailing, spacing: .zero) { Color.clear.frame(width: insets.trailing) }
                .ignoresSafeArea()
        }
    }
}

#Preview {
    NativeDashboardPager(
        router: NativeHomeRouter(context: DashboardPreviewFixtures.context),
        views: [
            DashboardPreviewFixtures.overview,
            DashboardPreviewFixtures.view(atPath: "areas-living_room"),
        ],
        selection: DashboardPreviewFixtures.overview.id,
        dashboardBackground: nil,
        onSelect: { _ in }
    ) { view in
        DashboardViewScreen(view: view)
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
