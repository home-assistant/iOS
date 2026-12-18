#if !os(watchOS)
import HAIconic
import SwiftUI

/// One row of the activity page: what changed, into what, where, by whom and when.
public struct HALogbookListEntry: Identifiable {
    /// Who or what caused the change, as the row's last line writes it.
    public struct Cause {
        /// The phrase before the name ("By automation: "), or all of it when there is no name.
        public let phrase: String
        /// The name written in the primary colour, when the cause is something with a name.
        public let name: String?

        public init(phrase: String, name: String? = nil) {
            self.phrase = phrase
            self.name = name
        }
    }

    public let id: String
    /// What changed: the entity's name, or what the entry is about.
    public let subject: String
    /// What it became, or what was said of it.
    public let value: String?
    /// Whether the value is a state, which the wide layout writes after an arrow.
    public let valueIsState: Bool
    /// Where it is: "Living Room ▸ Hue Bridge".
    public let context: String?
    public let cause: Cause?
    /// The time of day, with seconds.
    public let time: String
    /// The colour of its node: its state's, or its kind's.
    public let color: Color
    public let icon: MaterialDesignIcons?
    /// An automation or script running, whose node is a rounded square.
    public let isRun: Bool
    public let isUnavailable: Bool

    public init(
        id: String,
        subject: String,
        value: String? = nil,
        valueIsState: Bool = true,
        context: String? = nil,
        cause: Cause? = nil,
        time: String,
        color: Color,
        icon: MaterialDesignIcons? = nil,
        isRun: Bool = false,
        isUnavailable: Bool = false
    ) {
        self.id = id
        self.subject = subject
        self.value = value
        self.valueIsState = valueIsState
        self.context = context
        self.cause = cause
        self.time = time
        self.color = color
        self.icon = icon
        self.isRun = isRun
        self.isUnavailable = isUnavailable
    }
}
#endif
