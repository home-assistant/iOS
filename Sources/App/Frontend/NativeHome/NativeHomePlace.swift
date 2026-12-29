import Foundation

/// Where the user is among the native dashboards: the page the app is on, the screens pushed over
/// it, and what is presented over them.
///
/// Two are compared to tell whether the user went on with something else while a server's answer
/// was waited for.
struct NativeHomePlace: Equatable {
    let address: String?
    let path: [String]
    let areaSheet: NativeHomeSheet?
    let sheetPath: [String]
    let editor: NativeHomeSheet?
    let editorPath: [String]
    /// Whether the page the app is on is on screen.
    let isPageOnScreen: Bool
    /// Whether each of the things that can be presented over the pages is.
    let presented: [Bool]
}
