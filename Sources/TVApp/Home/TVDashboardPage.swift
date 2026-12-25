import Shared
import SwiftUI

/// A tab: a dashboard, and the pages its cards lead to on top of it.
struct TVDashboardPage: View {
    @ObservedObject var model: TVHomeModel
    let root: TVRoute

    @State private var path: [TVRoute] = []
    /// Counts the times the stack was made anew, for something to have focus.
    @State private var stack = 0
    /// The view chosen of a dashboard that has several.
    @State private var selectedView: String?

    var body: some View {
        NavigationStack(path: $path) {
            page(selectedRoot)
                .navigationDestination(for: TVRoute.self) { route in
                    page(route)
                }
        }
        .id(stack)
        .onAppear {
            // The tab that is shown is the one its cards' taps are about.
            model.navigate = { target in
                if let route = model.route(path: target, from: path.last ?? selectedRoot) {
                    path.append(route)
                } else {
                    model.alert = .unavailable
                }
            }
        }
        .onChange(of: views.map(\.id)) { _, ids in
            // Another device removed the view that is shown.
            if let selectedView, !ids.contains(selectedView) {
                self.selectedView = nil
            }
        }
        .onChange(of: path.firstIndex { model.view(for: $0) == nil }) { _, index in
            // So is a page that was gone to, with those that were gone to from it.
            if let index {
                path.removeSubrange(index...)
            }
        }
        .onChange(of: path.count) { before, after in
            if after < before {
                recoverFocus()
            }
        }
        .onChange(of: model.linkedRoute, initial: true) { _, route in
            guard let route, case .home = root else {
                return
            }
            path = route == root ? [] : [route]
            model.linkedRoute = nil
        }
    }

    /// tvOS gives focus back to what had it before a page was opened, and may leave the remote with nothing
    /// when another device removed that meanwhile. Making the stack anew has it look for something else, which
    /// it only does once the page has closed.
    private func recoverFocus() {
        Task {
            try? await Task.sleep(for: .milliseconds(700))
            let windows = UIApplication.shared.connectedScenes.compactMap { ($0 as? UIWindowScene)?.keyWindow }
            if windows.allSatisfy({ UIFocusSystem.focusSystem(for: $0)?.focusedItem == nil }) {
                stack += 1
            }
        }
    }

    @ViewBuilder private func page(_ route: TVRoute) -> some View {
        // A page that is gone stays as it was while it closes: without anything to have focus, the remote
        // would be left with nothing.
        if let view = model.view(for: route) ?? (path.contains(route) ? model.lastView(for: route) : nil) {
            TVDashboardView(
                view: view,
                dashboardBackground: model.background(for: route),
                title: title(of: view, at: route),
                theme: model.theme,
                featuredArea: route == .home(viewPath: NativeHomePath.overview) ? model.featuredArea : nil
            ) {
                if route == selectedRoot, views.count > 1 {
                    TVViewPicker(views: views, selection: $selectedView)
                }
            }
            // Drawn without colour while it is not the home as it is now, as on the iPhone.
            .saturation(model.isCurrent ? 1 : 0)
        } else {
            ContentUnavailableView(L10n.TvApp.Unavailable.title, systemImage: "rectangle.slash")
        }
    }

    /// What to call a page that was gone to from another. The first page of a tab has the tab's name.
    private func title(of view: HADashboardView, at route: TVRoute) -> String? {
        guard route != selectedRoot else {
            return nil
        }
        if let title = view.title {
            return title
        }
        // The summaries' pages (lights, climate, security) have no title of their own.
        if case let .home(viewPath) = route, let summary = HomeSummary(rawValue: viewPath) {
            return model.context.strings.home.label(for: summary)
        }
        return nil
    }

    private var selectedRoot: TVRoute {
        if case let .dashboard(urlPath, _) = root, let selectedView, views.contains(where: { $0.id == selectedView }) {
            return .dashboard(urlPath: urlPath, viewPath: selectedView)
        }
        return root
    }

    /// The views of the user's dashboard to choose from. A subview is only reached from a card, and
    /// the home's are.
    private var views: [HADashboardView] {
        guard case let .dashboard(urlPath, _) = root else {
            return []
        }
        return model.userDashboards.first { $0.urlPath == urlPath }?.dashboard.views.filter { !$0.isSubview } ?? []
    }
}

#Preview {
    TVDashboardPage(model: .preview, root: .home(viewPath: "overview"))
        .environmentObject(TVHomeModel.preview.context)
}
