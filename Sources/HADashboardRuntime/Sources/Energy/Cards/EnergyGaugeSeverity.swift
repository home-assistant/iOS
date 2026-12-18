import Foundation

/// The colour a percentage gauge fills with: the frontend's `severityMap`.
public enum EnergyGaugeSeverity: String, CaseIterable, Sendable {
    /// `--success-color`.
    case green
    /// `--warning-color`.
    case yellow
    /// `--error-color`.
    case red
    /// `--info-color`.
    case normal
}
