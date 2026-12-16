import Shared
import SwiftUI

/// A web view of its own on one page of a server's frontend, for the sheet a native dashboard
/// opens a web-only page in. It signs in like the app's main web view and leaves no trace of where
/// it went: the page the app reopens on is still the main web view's.
struct NativeHomeWebPageView: UIViewControllerRepresentable {
    let server: Server
    let path: String
    /// Called with each address the page moves to.
    var onNavigate: ((String) -> Void)?

    func makeUIViewController(context: Context) -> WebViewController {
        let controller = WebViewController(server: server)
        controller.presentedPath = path
        controller.onPresentedPathChange = onNavigate
        return controller
    }

    func updateUIViewController(_ webViewController: WebViewController, context: Context) {
        // No-op: a sheet is for one page, and another page is another sheet.
    }

    static func dismantleUIViewController(_ webViewController: WebViewController, coordinator: ()) {
        webViewController.retireFrontend()
    }
}

#Preview {
    NativeHomeWebPageView(server: ServerFixture.standard, path: "/config/repairs")
}
