import Foundation

/// One line of an entity's context: its floor, its area, its device or its integration, with the
/// page of the server's settings that is about it.
struct RelatedContextEntry: Identifiable, Equatable {
    let label: String
    let value: String
    let icon: MaterialDesignIcons
    /// Where a tap leads, when it leads anywhere.
    let path: String?

    var id: String { label }
}
