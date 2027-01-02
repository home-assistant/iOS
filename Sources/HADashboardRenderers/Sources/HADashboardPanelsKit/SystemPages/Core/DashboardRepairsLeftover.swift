import Foundation

/// What the repairs page's menu opens besides the repairs (`ha-config-repairs-dashboard`'s
/// overflow menu): the system information and the integrations' startup times.
public enum DashboardRepairsLeftover: String, Identifiable, CaseIterable {
    case systemInformation
    case integrationStartup

    public var id: String { rawValue }
}
