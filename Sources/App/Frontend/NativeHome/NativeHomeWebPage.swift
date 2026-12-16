import Foundation

/// A page of the web frontend opened from a native dashboard: one the app has no native version
/// of, shown in a sheet over the dashboard rather than in its place.
struct NativeHomeWebPage: Identifiable, Equatable {
    let id = UUID()
    /// The page's address in the frontend, with its query.
    let path: String
    /// What was tapped to open it, which the sheet grows out of.
    let sourceID: String?
}
