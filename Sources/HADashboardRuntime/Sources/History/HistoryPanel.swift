import Foundation

/// The server's pages of the past, by the address they are served under.
public enum HistoryPanel: String, CaseIterable, Sendable {
    /// What entities read and went through, as charts.
    case history
    /// What happened, as a list.
    case logbook
}
