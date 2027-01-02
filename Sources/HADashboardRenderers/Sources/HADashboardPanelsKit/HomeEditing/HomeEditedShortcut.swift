import HADashboardUIKit

/// A link of the home editor's list while its own editor is open: the link, and its place in the
/// list, where what the editor makes goes back.
struct HomeEditedShortcut: Identifiable, Equatable {
    let index: Int
    let shortcut: HomeCustomShortcut

    var id: Int { index }
}
