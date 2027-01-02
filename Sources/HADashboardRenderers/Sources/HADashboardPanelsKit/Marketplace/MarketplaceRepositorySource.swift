import HADashboardUIKit

/// Which repository a page is to show, and how it was asked for.
enum MarketplaceRepositorySource: Equatable, Sendable {
    /// From a list.
    case id(String)
    /// From a My link, which can name one the Marketplace does not list yet. It is added first when
    /// the link says what type it is.
    case link(fullName: String, type: MarketplaceRepositoryType?)
    /// An address that names none.
    case none
}
