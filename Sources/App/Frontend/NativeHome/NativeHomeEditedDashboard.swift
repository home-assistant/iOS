import Foundation

/// The dashboard whose editor is presented over its page, and the view it was opened on.
struct NativeHomeEditedDashboard: Identifiable, Equatable {
    /// The dashboard's address on the server: `lovelace` for the overview.
    let urlPath: String
    /// The view the editor opens on, as numbered in the stored configuration.
    let viewIndex: Int
    /// What that view is called in an address: its path, or its number when it has none. `nil` in
    /// a dashboard with no views.
    let viewId: String?
    /// The view the page under the editor was opened on, as its address has it. It is another one
    /// than is shown when the dashboard no longer has it, and `nil` when the address names none.
    let viewPath: String?

    var id: String {
        urlPath
    }
}
