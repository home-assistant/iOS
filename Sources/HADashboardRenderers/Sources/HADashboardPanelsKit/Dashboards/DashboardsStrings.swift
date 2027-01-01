import Foundation

/// The words of the dashboards slice's pages. English by default, as the frontend writes them in
/// `src/translations/en.json` (the key each comes from is said where it is not obvious). The host
/// sets its translations in ``EnvironmentValues/dashboardsStrings``.
/// Held by reference, as the pages' other words are: a view that reads them from the environment
/// then carries a pointer rather than every word, which on a phone's main thread is the difference
/// between a form that opens and a stack that overflows.
public final class DashboardsStrings: @unchecked Sendable {
    public var common = DashboardsCommonStrings()
    public var management = DashboardsManagementStrings()
    public var myLinks = DashboardsMyLinkStrings()
    public var energy = DashboardsEnergyStrings()
    public var profile = DashboardsProfileStrings()

    public init() {}
}
