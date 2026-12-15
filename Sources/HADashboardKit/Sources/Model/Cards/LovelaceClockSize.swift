import Foundation

/// How large a clock card's time is. `clock_size` in the frontend.
public enum LovelaceClockSize: String, Equatable, Sendable {
    case small
    case medium
    case large
    case unknown
}
