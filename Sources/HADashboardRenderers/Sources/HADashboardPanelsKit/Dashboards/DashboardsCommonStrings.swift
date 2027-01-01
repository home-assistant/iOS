import Foundation

/// The words the dashboards slice's pages share (`ui.common.*`).
public struct DashboardsCommonStrings: Sendable {
    public var ok = "OK"
    public var cancel = "Cancel"
    public var delete = "Delete"
    public var save = "Save"
    public var reset = "Reset"
    public var menu = "Menu"
    public var close = "Close"
    public var add = "Add"
    public var edit = "Edit"
    public var next = "Next"
    public var back = "Back"
    public var remove = "Remove"
    /// What is said when the server refused and gave no reason.
    public var unknownError = "Unknown error"
    /// What a page says when it could not read what it shows.
    public var failedToLoad = "Something went wrong while loading."

    public init() {}
}
