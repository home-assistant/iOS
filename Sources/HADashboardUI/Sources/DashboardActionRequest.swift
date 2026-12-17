import Foundation

/// What a tap on a dashboard asks its host to do, once the action's own details are settled.
///
/// Cards do not know how to open a page or call the server; they hand one of these to the
/// ``DashboardContext``, and whoever shows the dashboard carries it out.
public enum DashboardActionRequest: Equatable {
    /// Open a path: another view of the dashboard, or another page of the frontend. `origin` is
    /// what was tapped to go there.
    case navigate(path: String, origin: DashboardNavigationOrigin = .card)
    /// Show the details of an entity.
    case moreInfo(entityId: String)
    /// Run the entity's main action: toggle a light, press a button, lock or unlock a lock.
    case toggle(entityId: String)
    case performAction(HADashboardServiceCall)
    case openURL(String)
    case assist
    /// An event for the home panel: "add a device", "assign an area to this device".
    case homePanel(HADashboardValue)
    /// Ask before running an action whose configuration says to. Whoever shows the dashboard
    /// asks, and hands the request back to ``DashboardContext/confirm(_:)`` on a yes.
    case confirm(DashboardConfirmationRequest)
    /// An action the dashboard has no way to carry out, by the name its configuration gives it.
    case unsupported(action: String)
    /// A card feature with no native control yet, by its `type`.
    case unsupportedFeature(type: String)
    /// Something the dashboards offer that has no native version yet.
    case unavailable(DashboardUnavailableFeature)
}
