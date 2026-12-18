import Foundation

/// A badge of the Now view, in the order it shows them.
public enum EnergyBadge: Equatable, Sendable {
    /// "Power usage": what the home draws right now.
    case powerTotal
    /// "Gas flow rate" and "Water flow rate".
    case gasTotal
    case waterTotal
    /// A battery's state of charge entity, named after the battery when there are several.
    case batteryStateOfCharge(entity: String, name: String?, showsName: Bool)
}
