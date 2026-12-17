#if !os(watchOS)
import HAIconic
import SwiftUI

/// One row of a list of settings pages: what the page is called, a line about it, and its icon
/// on a disc of its colour.
public struct HAConfigNavigationItem: Identifiable {
    public let id: String
    public let title: String
    public let description: String?
    public let icon: MaterialDesignIcons
    /// The colour of the disc. `nil` leaves the icon bare, in the secondary text colour.
    public let iconColor: Color?

    public init(
        id: String,
        title: String,
        description: String? = nil,
        icon: MaterialDesignIcons,
        iconColor: Color? = nil
    ) {
        self.id = id
        self.title = title
        self.description = description
        self.icon = icon
        self.iconColor = iconColor
    }
}
#endif
