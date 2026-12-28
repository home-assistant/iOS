import Foundation
import Shared

/// The page a new window opens on, carried by the activity that asks for the window.
struct NewWindowPage: Equatable {
    private enum Key {
        static let server = "server"
        static let path = "path"
    }

    let serverId: String
    let path: String

    init(serverId: String, path: String) {
        self.serverId = serverId
        self.path = path
    }

    /// `nil` for a window that was asked for without a page.
    init?(activity: NSUserActivity) {
        guard activity.activityType == SceneActivity.webView.activityIdentifier,
              let serverId = activity.userInfo?[Key.server] as? String,
              let path = activity.userInfo?[Key.path] as? String else {
            return nil
        }
        self.init(serverId: serverId, path: path)
    }

    var activity: NSUserActivity {
        SceneActivity.webView.activity(with: [Key.server: serverId, Key.path: path])
    }
}
