import Foundation

/// A tab of the energy dashboard, by the path the frontend gives it. Its title is
/// `ui.panel.energy.title.<path>`, except the setup view's, which takes the panel's title.
public enum EnergyViewPath: String, CaseIterable, Sendable {
    /// "Summary".
    case overview
    case electricity
    case gas
    case water
    /// Live power and flow rates.
    case now
    /// Nothing is set up yet: the setup wizard.
    case setup

    /// The translation key of its title, `nil` for the setup view.
    public var titleKey: String? {
        self == .setup ? nil : "ui.panel.energy.title.\(rawValue)"
    }

    /// The collection its cards read: the Now view keeps a period of its own (always today,
    /// rolling over at midnight); the others share one.
    public var collectionKey: String {
        self == .now ? "energy_dashboard_now" : "energy_dashboard"
    }

    /// The tab of `/config/energy` its edit button opens.
    public var configurationTab: String {
        switch self {
        case .gas, .water: rawValue
        case .overview, .electricity, .now, .setup: EnergyViewPath.electricity.rawValue
        }
    }
}
