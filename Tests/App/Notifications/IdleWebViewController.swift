@testable import HomeAssistant
@testable import Shared
import UIKit
import WebKit

/// Web view controllers that never load anything, for code that reaches the scene's controller
/// through `Current.sceneManager.webViewControllerPromise`. Each is retired before it starts, so every
/// load is refused, and given a plain view so nothing triggers `viewDidLoad` (which would start the
/// frontend's observers and connection).
enum IdleWebViewController {
    /// Fake servers point at a loopback port nothing listens on, so even a stray request goes nowhere.
    static func loopbackServer(webhookID: String = UUID().uuidString) -> Server {
        Server.fake { info in
            info.connection.webhookID = webhookID
            info.connection.set(address: URL(string: "http://127.0.0.1:9"), for: .external)
        }
    }

    static func make(server: Server = loopbackServer()) -> WebViewController {
        let controller = WebViewController(server: server)
        controller.isRetired = true
        controller.webView = WKWebView()
        controller.view = UIView()
        return controller
    }
}
