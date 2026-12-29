import Foundation
import HANetworking

public extension ServerManager {
    /// The servers the watch app uses: all of them but those switched off for it on the iPhone. How the watch
    /// is signed in has to do with all of them.
    ///
    /// Reads the database, so not from a view's body.
    var shownOnWatch: [Server] {
        let hiddenServerIds = WatchServerSettings.hiddenServerIds()
        return all.filter { !hiddenServerIds.contains($0.identifier.rawValue) }
    }
}
