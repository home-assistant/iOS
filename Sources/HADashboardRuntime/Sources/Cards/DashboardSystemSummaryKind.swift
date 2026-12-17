import Foundation

/// Which of the administrator's counters a system summary card shows.
public enum DashboardSystemSummaryKind {
    /// Open repair issues: the frontend's `hui-repairs-card`.
    case repairs
    /// Updates waiting to be installed: `hui-updates-card`.
    case updates
    /// Discovered devices waiting to be set up: `hui-discovered-devices-card`.
    case discoveredDevices
}
