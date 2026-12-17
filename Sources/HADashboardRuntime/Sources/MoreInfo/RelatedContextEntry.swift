import Foundation

/// One line of an entity's context: its floor, its area, its device or its integration, with the
/// page of the server's settings that is about it.
public struct RelatedContextEntry: Identifiable, Equatable {
    public let label: String
    public let value: String
    public let icon: MaterialDesignIcons
    /// Where a tap leads, when it leads anywhere.
    public let path: String?

    public init(label: String, value: String, icon: MaterialDesignIcons, path: String?) {
        self.label = label
        self.value = value
        self.icon = icon
        self.path = path
    }

    public var id: String { label }
}
