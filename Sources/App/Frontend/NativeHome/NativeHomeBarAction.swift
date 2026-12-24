import SFSafeSymbols
import SwiftUI

/// What a page of the native home offers in its bar besides the profile and the bell: the search,
/// Assist and the editor of the page on screen, in the order the bar lists them.
enum NativeHomeBarAction: String, CaseIterable, Identifiable {
    case search
    case assist
    case edit

    var id: String { rawValue }

    /// What the action is drawn with: Assist has its own symbol, the one it has everywhere else in
    /// the app, and the others the system's.
    var icon: Image {
        switch self {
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
    ///   - hasAssist: Whether the server has Assist.
    ///   - hasEditor: Whether the page on screen has an editor to open.
    ///   - tabBarHasSearch: Whether the tab bar on screen already has the search tab: the search
    ///     is one tap away there, and is not repeated in the bar above.
    static func offered(hasAssist: Bool, hasEditor: Bool, tabBarHasSearch: Bool) -> [NativeHomeBarAction] {
        allCases.filter { action in
            switch action {
            case .search: !tabBarHasSearch
            case .assist: hasAssist
            case .edit: hasEditor
            }
        }
    }
}
