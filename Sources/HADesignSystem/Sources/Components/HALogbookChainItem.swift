#if !os(watchOS)
import HAIconic
import SwiftUI

/// One step of what led to an entry of the activity: what caused it, the automation or script
/// that ran, and what changed.
public struct HALogbookChainItem: Identifiable {
    public let id: String
    public let name: String
    public let secondary: String?
    /// What it became, or did ("Triggered").
    public let value: String?
    /// When, to the millisecond.
    public let time: String?
    public let color: Color
    public let icon: MaterialDesignIcons?
    /// A person, drawn by their initials rather than an icon.
    public let initials: String?
    /// An automation or script running, whose node is a rounded square.
    public let isRun: Bool
    /// Whether a tap opens its entity's details.
    public let isTappable: Bool

    public init(
        id: String,
        name: String,
        secondary: String? = nil,
        value: String? = nil,
        time: String? = nil,
        color: Color,
        icon: MaterialDesignIcons? = nil,
        initials: String? = nil,
        isRun: Bool = false,
        isTappable: Bool = false
    ) {
        self.id = id
        self.name = name
        self.secondary = secondary
        self.value = value
        self.time = time
        self.color = color
        self.icon = icon
        self.initials = initials
        self.isRun = isRun
        self.isTappable = isTappable
    }
}
#endif
