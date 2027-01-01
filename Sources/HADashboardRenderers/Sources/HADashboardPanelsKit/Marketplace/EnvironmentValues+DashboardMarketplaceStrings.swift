import SwiftUI

private struct DashboardMarketplaceStringsKey: EnvironmentKey {
    static let defaultValue = DashboardMarketplaceStrings()
}

public extension EnvironmentValues {
    /// The words the Marketplace pages say. English unless the host sets its translations here.
    var dashboardMarketplaceStrings: DashboardMarketplaceStrings {
        get { self[DashboardMarketplaceStringsKey.self] }
        set { self[DashboardMarketplaceStringsKey.self] = newValue }
    }
}
