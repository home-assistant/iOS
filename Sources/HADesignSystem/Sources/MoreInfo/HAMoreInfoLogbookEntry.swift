#if !os(watchOS)
import SwiftUI

/// One line of an entity's activity: what it became, in the colour of that state, who or what
/// caused it, and when.
public struct HAMoreInfoLogbookEntry: Identifiable {
    public let id: String
    public let text: String
    /// The colour of the dot, the state's own.
    public let color: Color
    public let cause: HALogbookCause?
    /// Who or what the cause was, for the badge to be read out as.
    public let causeName: String
    /// The time of day it happened at, as it is to be read.
    public let time: String?

    public init(
        id: String,
        text: String,
        color: Color,
        cause: HALogbookCause? = nil,
        causeName: String = "",
        time: String? = nil
    ) {
        self.id = id
        self.text = text
        self.color = color
        self.cause = cause
        self.causeName = causeName
        self.time = time
    }
}
#endif
