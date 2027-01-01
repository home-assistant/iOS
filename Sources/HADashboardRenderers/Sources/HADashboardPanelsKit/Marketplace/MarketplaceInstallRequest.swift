import Foundation
import HADashboardUIKit

/// An installation that was asked for: what the install sheet opens with.
struct MarketplaceInstallRequest: Identifiable, Equatable {
    let id = UUID()
    let repository: MarketplaceRepository
    /// Starts with the installed version instead of the newest.
    var reinstalls = false
    /// Lists the versions to choose from.
    var choosesVersion = false
}
