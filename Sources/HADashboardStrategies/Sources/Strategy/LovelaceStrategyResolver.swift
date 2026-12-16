import Foundation
import HADashboardKit

/// Turns the `strategy:` entries of a dashboard into the views and cards they stand for, as the
/// frontend's `generateLovelaceDashboardStrategy` and `generateLovelaceViewStrategy` do.
///
/// The home dashboard is two levels of strategy: the dashboard generates a list of views, and each
/// view generates its sections when it is opened. That keeps opening the dashboard from costing a
/// pass over every area of the home.
public struct LovelaceStrategyResolver: Sendable {
    public let hass: HomeAssistantSnapshot
    public let strings: HomeDashboardStrings

    public init(hass: HomeAssistantSnapshot, strings: HomeDashboardStrings = HomeDashboardStrings()) {
        self.hass = hass
        self.strings = strings
    }

    /// The strategy types this resolver generates.
    public static let supportedDashboardStrategies: Set<String> = [HomeDashboardStrategy.type]

    /// The built-in home dashboard, generated with the options the user saved for it.
    ///
    /// - Parameter options: the `strategy:` mapping the frontend's home panel builds: `type: home`
    ///   with the user's favorites, hidden entities, shortcuts and alert entities.
    public func homeDashboard(options: LovelaceValue = ["type": "home", "home_panel": true]) -> LovelaceDashboard {
        dashboard(LovelaceDashboard(views: [], strategy: LovelaceStrategyReference(type: "home", options: options)))
    }

    /// The dashboard with its own strategy resolved. Its views may still be strategies, see
    /// ``view(_:)``. A dashboard without a strategy, or with one this resolver does not know, is
    /// returned as it is.
    public func dashboard(_ dashboard: LovelaceDashboard) -> LovelaceDashboard {
        guard let strategy = dashboard.strategy else {
            return dashboard
        }
        switch strategy.type {
        case HomeDashboardStrategy.type:
            let generated = HomeDashboardStrategy.generate(config: strategy.options, hass: hass, strings: strings)
            // What a strategy generates is read the way any other dashboard is.
            return (try? LovelaceParser.dashboard(from: generated)) ?? dashboard
        default:
            return dashboard
        }
    }

    /// The view with its strategy resolved: the sections, cards and badges it generates, under the
    /// title, path and icon the view already had. A view without a strategy is returned as it is.
    /// The panels the home dashboard's summaries open, each a dashboard of one generated view.
    public static let summaryPanels: Set<String> = [
        LightViewStrategy.type, ClimateViewStrategy.type, SecurityViewStrategy.type,
    ]

    /// The view of one of the summary panels (`light`, `climate`, `security`).
    ///
    /// - Parameter options: What the user set for the panel in the frontend: the entities they
    ///   hid, and for security their favorites and alerts.
    public func summaryView(panel: String, options: LovelaceValue = [:]) -> LovelaceView? {
        let generated: LovelaceValue
        switch panel {
        case LightViewStrategy.type:
            generated = LightViewStrategy.generate(config: options, hass: hass, strings: strings)
        case ClimateViewStrategy.type:
            generated = ClimateViewStrategy.generate(config: options, hass: hass, strings: strings)
        case SecurityViewStrategy.type:
            generated = SecurityViewStrategy.generate(config: options, hass: hass, strings: strings)
        default:
            return nil
        }
        return LovelaceParser.view(from: generated.merging(["path": .string(panel)]))
    }

    public func view(_ view: LovelaceView) -> LovelaceView {
        guard let strategy = view.strategy else {
            return view
        }
        let generated: LovelaceValue?
        switch strategy.type {
        case HomeOverviewViewStrategy.type:
            generated = HomeOverviewViewStrategy.generate(config: strategy.options, hass: hass, strings: strings)
        case HomeAreaViewStrategy.type:
            generated = HomeAreaViewStrategy.generate(config: strategy.options, hass: hass, strings: strings)
        case HomeMediaPlayersViewStrategy.type:
            generated = HomeMediaPlayersViewStrategy.generate(hass: hass, strings: strings)
        case HomeOtherDevicesViewStrategy.type:
            generated = HomeOtherDevicesViewStrategy.generate(config: strategy.options, hass: hass, strings: strings)
        default:
            generated = nil
        }
        guard let generated else {
            return view
        }
        // What the view said about itself stays, under what the strategy generated.
        let base: [String: LovelaceValue] = [
            "title": LovelaceValue(view.title),
            "path": LovelaceValue(view.path),
            "icon": LovelaceValue(view.icon),
            "subview": .bool(view.isSubview),
            "back_path": LovelaceValue(view.backPath),
        ]
        let merged = LovelaceValue.object(base.filter { !$0.value.isNull })
            .merging(generated.objectValue ?? [:])
        return LovelaceParser.view(from: merged)
    }
}
