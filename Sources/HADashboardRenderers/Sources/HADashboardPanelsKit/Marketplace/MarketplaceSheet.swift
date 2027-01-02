import Foundation

/// The sheets a repository's actions open.
enum MarketplaceSheet: Identifiable, Equatable {
    case install(MarketplaceInstallRequest)
    case inUse(MarketplaceInUse)

    var id: String {
        switch self {
        case let .install(request): "install-\(request.id)"
        case let .inUse(use): "in-use-\(use.repository.id)"
        }
    }
}
