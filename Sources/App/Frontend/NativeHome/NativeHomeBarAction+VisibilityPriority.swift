import SwiftUI

#if !targetEnvironment(macCatalyst)
extension NativeHomeBarAction {
    /// How long the action stays in the bar as it runs out of room, under the profile and the
    /// bell, which stay longest: the page's editor is nowhere else, so it goes last; what adds to
    /// Home Assistant is also in the settings; Assist is also in the app's own tabs and shortcuts;
    /// the search goes first, being a pull or a tab away on most screens.
    @available(iOS 27.0, *)
    var visibilityPriority: ToolbarItemVisibilityPriority {
        switch self {
        case .edit: .automatic
        case .add: Self.belowTheEditor
        case .assist: ToolbarItemVisibilityPriority(lowerThan: Self.belowTheEditor)
        case .search: .low
        }
    }

    @available(iOS 27.0, *)
    private static var belowTheEditor: ToolbarItemVisibilityPriority {
        ToolbarItemVisibilityPriority(lowerThan: .automatic)
    }
}
#endif
