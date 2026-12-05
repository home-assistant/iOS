#if os(iOS)
import Foundation
import Network

/// What the current network path says about the cost of using it.
public struct NetworkPathStatus: Equatable {
    /// Whether the path can reach anything at all.
    public var isSatisfied: Bool
    /// Whether Low Data Mode is on for the interface the path uses.
    public var isConstrained: Bool
    /// Whether the path uses an interface iOS considers expensive, such as cellular or a hotspot.
    public var isExpensive: Bool

    public init(isSatisfied: Bool, isConstrained: Bool, isExpensive: Bool) {
        self.isSatisfied = isSatisfied
        self.isConstrained = isConstrained
        self.isExpensive = isExpensive
    }

    init(path: NWPath) {
        self.init(
            isSatisfied: path.status == .satisfied,
            isConstrained: path.isConstrained,
            isExpensive: path.isExpensive
        )
    }
}
#endif
