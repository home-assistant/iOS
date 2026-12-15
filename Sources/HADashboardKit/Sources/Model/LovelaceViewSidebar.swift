import Foundation

/// The narrow column a `sections` view shows beside its sections on a wide screen.
public struct LovelaceViewSidebar: Equatable, Sendable {
    public let sections: [LovelaceSection]
    public let visibility: [LovelaceCondition]

    init(value: LovelaceValue) {
        self.sections = LovelaceSection.list(from: value["sections"])
        self.visibility = LovelaceCondition.list(from: value["visibility"])
    }
}
