#if !os(watchOS)
import HAIconic

/// The areas of one floor a vacuum can be sent to, or the ones on no floor.
public struct HAMoreInfoVacuumAreaSection: Identifiable {
    public let id: String
    /// The floor's name. Left out where there is a single group, which needs none.
    public let title: String?
    public let icon: MaterialDesignIcons?
    public let areas: [HAMoreInfoVacuumArea]

    public init(id: String, title: String? = nil, icon: MaterialDesignIcons? = nil, areas: [HAMoreInfoVacuumArea]) {
        self.id = id
        self.title = title
        self.icon = icon
        self.areas = areas
    }
}
#endif
