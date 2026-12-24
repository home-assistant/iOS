import SFSafeSymbols
import SwiftUI

/// What a page of the native home offers in its bar besides the profile and the bell: adding
/// to Home Assistant, the search, Assist and the editor of the page on screen, in the order the bar
/// lists them.
enum NativeHomeBarAction: String, CaseIterable, Identifiable {
    case add
    case search
    case assist
    case edit

    var id: String { rawValue }

    /// What the action is drawn with: Assist has its own symbol, the one it has everywhere else in
    /// the app, and the others the system's.
    var icon: Image {
        switch self {
        case .add: Image(systemSymbol: .plus)
        case .search: Image(systemSymbol: .magnifyingglass)
        case .assist: Image(Self.assistSymbolName)
        case .edit: Image(systemSymbol: .pencil)
        }
    }

    /// Assist's symbol in the app's asset catalogue.
    static let assistSymbolName = "message-processing-outline"

    /// What the bar offers, in its order.
    ///
    /// - Parameters:
    ///   - canAdd: Whether the page on screen offers to add to Home Assistant, and the user may.
    ///   - hasAssist: Whether the server has Assist.
    ///   - hasEditor: Whether the page on screen has an editor to open.
    ///   - tabBarHasSearch: Whether the tab bar on screen already has the search tab: the search
    ///     is one tap away there, and is not repeated in the bar above.
    static func offered(
        canAdd: Bool,
        hasAssist: Bool,
        hasEditor: Bool,
        tabBarHasSearch: Bool
    ) -> [NativeHomeBarAction] {
        allCases.filter { action in
            switch action {
            case .add: canAdd
            case .search: !tabBarHasSearch
            case .assist: hasAssist
            case .edit: hasEditor
            }
        }
    }

    /// Which of `actions` are in the bar's "…" menu rather than buttons of their own: Assist and the
    /// editor where the screen is narrow, and none where it is wide. One alone stays a button, as a
    /// menu of one row would only be a tap more.
    ///
    /// - Parameter hasCloseButton: Whether the bar starts with the button that closes the page. Its
    ///   place comes out of the title's, so the search is in the menu too.
    static func gathered(
        _ actions: [NativeHomeBarAction],
        isCompact: Bool,
        hasCloseButton: Bool
    ) -> [NativeHomeBarAction] {
        let gathered = actions.filter { action in
            switch action {
            case .add: false
            case .search: hasCloseButton
            case .assist, .edit: true
            }
        }
        return isCompact && gathered.count > 1 ? gathered : []
    }
}
