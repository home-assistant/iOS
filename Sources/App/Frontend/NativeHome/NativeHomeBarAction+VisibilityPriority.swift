import SwiftUI

#if !targetEnvironment(macCatalyst)
extension NativeHomeBarAction {
    /// How long the action stays in the bar as it runs out of room, under the profile and the
    /// bell, which stay longest: the page's editor is nowhere else, so it goes last; Assist is
    /// also in the app's own tabs and shortcuts; the search goes first, being a pull or a tab
    /// away on most screens.
    @available(iOS 27.0, *)
    var visibilityPriority: ToolbarItemVisibilityPriority {
        switch self {
        case .edit: .automatic
        case .assist: ToolbarItemVisibilityPriority(lowerThan: .automatic)
        case .search: .low
        }
    }
}
#endif
