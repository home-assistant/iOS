import HADashboardUI
import SwiftUI

/// What the demo does with what a dashboard asks of its host: it opens an entity's details and
/// goes to another view of the dashboard, and says what anything else would have done, since
/// there is no server to do it.
@MainActor
final class DemoHost: ObservableObject {
    /// The views of the preview home's dashboard, in its order.
    let views: [HADashboardView]
    /// The views pushed, by their paths.
    @Published var path: [String] = []
    @Published var moreInfo: DashboardMoreInfoTarget?
    /// What the last request would have done with a server.
    @Published var message: String?

    let context = DashboardPreviewFixtures.context

    init() {
        let dashboard = DashboardPreviewFixtures.resolver.homeDashboard(options: [
            "type": "home",
            "home_panel": true,
            "favorite_entities": ["light.ceiling", "climate.living_room", "lock.front_door"],
            "hide_suggested_entities": true,
        ])
        self.views = dashboard.views.compactMap { view in
            view.path.map { DashboardPreviewFixtures.view(atPath: $0) }
        }
        context.perform = { [weak self] request in
            self?.handle(request)
        }
    }

    func view(atPath path: String) -> HADashboardView? {
        views.first { $0.path == path }
    }

    private func handle(_ request: DashboardActionRequest) {
        switch request {
        case let .moreInfo(entityId):
            moreInfo = DashboardMoreInfoTarget(entityId: entityId)
        case let .navigate(path, _):
            // "/home/areas-kitchen", or a view's own path.
            let viewPath = path.split(separator: "/").last.map(String.init) ?? path
            if view(atPath: viewPath) != nil {
                self.path.append(viewPath)
            } else {
                message = "Would open \(path)"
            }
        case let .toggle(entityId):
            message = "Would toggle \(context.entityName(entityId))"
        case let .performAction(call):
            message = "Would call \(call.domain).\(call.service)"
        case let .openURL(url):
            message = "Would open \(url)"
        case .assist:
            message = "Would open Assist"
        case .homePanel:
            message = "Would ask the home panel"
        case let .confirm(confirmation):
            message = context.confirmationText(for: confirmation)
        case let .unsupported(action):
            message = "The \(action) action has no native version yet"
        case let .unsupportedFeature(type):
            message = "The \(type) feature has no native version yet"
        case let .unavailable(feature):
            message = "\(feature.rawValue) has no native version yet"
        }
    }
}
