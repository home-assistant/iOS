import Foundation
import HADashboardUIKit

/// An integration that cannot be uninstalled yet, with the config entries that run on its files.
struct MarketplaceInUse: Equatable {
    let repository: MarketplaceRepository
    let entries: [ConfigEntry]
}
