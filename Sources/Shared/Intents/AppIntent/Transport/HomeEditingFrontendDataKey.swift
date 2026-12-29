import Foundation

/// The keys the frontend keeps for everyone under (`frontend/get_system_data` and its save) that
/// the editors around the home dashboard read and save.
///
/// These are the only keys ``HomeEditingAppIntent`` reads or saves under.
public enum HomeEditingFrontendDataKey: String, CaseIterable, Sendable {
    /// The home dashboard: its favourites, its shortcuts and what it hides.
    case home
    /// The security summary: its alerts, its favourites and what it hides.
    case security
    /// What onboarding left, which says whether the home dashboard is new to the server.
    case core

    /// What the editors read.
    public static let readable: Set<HomeEditingFrontendDataKey> = [.home, .security, .core]
    /// What the editors save: never what onboarding left, which also holds the dashboard everyone
    /// opens on.
    public static let writable: Set<HomeEditingFrontendDataKey> = [.home, .security]
}
