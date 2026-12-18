import Foundation

/// What a stretch is compared with: the frontend's `CompareMode`.
public enum EnergyCompareMode: String, CaseIterable, Sendable {
    /// The stretch of the same length just before.
    case previous
    /// The same stretch a year before.
    case yearOverYear = "yoy"
}
