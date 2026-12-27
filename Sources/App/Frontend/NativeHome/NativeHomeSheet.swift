import Foundation

/// A view of a dashboard presented in a sheet over the screen it was opened from: an area of the
/// home dashboard, from its tile on the overview. Or an editor presented over the whole screen.
struct NativeHomeSheet: Identifiable, Equatable {
    let id = UUID()
    /// The view, as an element of a native stack's path.
    let route: String
    /// What was tapped to open it, which the sheet grows out of.
    let sourceID: String?
}
