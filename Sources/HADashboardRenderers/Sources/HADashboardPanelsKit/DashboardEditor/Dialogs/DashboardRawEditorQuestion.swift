/// What the editor of the whole configuration asks or says before it goes on (`hui-editor`).
enum DashboardRawEditorQuestion: Equatable {
    /// Whether to leave without what was written.
    case leave
    /// Whether to forget the dashboard's configuration: nothing is left of the text.
    case reset
    /// Whether to save although the comments in it are lost.
    case comments
    /// What was written cannot be saved, and why.
    case problem(String)
    /// Resources are no longer part of a dashboard. It is saved all the same.
    case resources
}
