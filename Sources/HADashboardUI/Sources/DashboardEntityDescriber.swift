import HAKit
import SwiftUI

/// What the app knows about entities that a dashboard shows as it is told: which icon one has.
///
/// The renderer decides how a card is put together. What an entity looks and reads like is the
/// app's to say, the same way everywhere it shows that entity, so it is handed in. The defaults
/// are plain, for previews and tests.
public struct DashboardEntityDescriber {
    /// The icon of an entity, from its own attributes, its integration or its domain and state.
    public var icon: (_ entity: HAEntity) -> MaterialDesignIcons = { _ in .helpCircleOutlineIcon }
    /// The icon of a domain, for an entity whose state is not known.
    public var domainIcon: (_ domain: Domain) -> MaterialDesignIcons = { _ in .helpCircleOutlineIcon }
    public init() {}
}
