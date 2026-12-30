import Shared
import UIKit

/// The app's own pages, standing where the web frontend would for whoever drives "the frontend":
/// the app coordinator, which opens links, notifications and shortcuts in it.
///
/// While the native home is on there is no web view to hand those to. A page the app draws is
/// shown; any other is said to have no native version yet.
@MainActor
final class NativeHomeFrontend: @preconcurrency WebFrontend {
    let server: Server
    /// The window the pages are in, for what is presented over them. Set by whoever hosts them.
    weak var window: UIWindow?

    let viewModel: NativeHomeViewModel
    private let showRoot: () -> Void
    private weak var presentedOverlay: UIViewController?

    /// What a link shows that is not a page of the server's interface: files and the API, which
    /// open outside the app.
    private static let externalPathPrefixes = ["/api", "/static", "/hacsfiles", "/local"]

    /// - Parameter showRoot: takes the app back to the page it opens on.
    init(viewModel: NativeHomeViewModel, showRoot: @escaping () -> Void) {
        self.server = viewModel.server
        self.viewModel = viewModel
        self.showRoot = showRoot
    }

    var presentationWindow: UIWindow? {
        window ?? NativeTabBarButtonLocator.keyWindow
    }

    func show(alert: ServerAlert) {
        Current.Log.info("showing alert \(alert)")
        if #available(iOS 18, *) {
            ToastPresenter.shared.show(toast: Toast(serverAlert: alert))
        }
    }

    /// Shows Assist over the app's own pages, as a link that opens the app on it asks, talking to
    /// the server the link names.
    func showAssist(server: Server, pipelineId: String, startsListening: Bool) {
        viewModel.showAssist(pipelineId: pipelineId, startsListening: startsListening, server: server)
    }

    func open(inline url: URL, avoidUnnecessaryReload: Bool) {
        guard Self.externalPathPrefixes.allSatisfy({ !url.path.hasPrefix($0) }) else {
            URLOpener.shared.open(url, options: [:], completionHandler: nil)
            return
        }
        open(address: Self.address(of: url))
    }

    func openPanel(_ url: URL) {
        open(address: Self.address(of: url))
    }

    /// Goes to a page by its address, as a link the app was opened with names it. The server's
    /// address with no page is the page the app opens on.
    func open(address: String) {
        guard !Self.isRoot(address) else {
            viewModel.router.dismissAll()
            viewModel.router.forgetPendingAddress()
            showRoot()
            // An entity's link is the server's address with the entity to show over its first page.
            if let entityId = NativeHomeRouter.entityId(inAddress: address) {
                viewModel.router.showDetails(of: entityId)
            }
            return
        }
        viewModel.router.open(address: address)
    }

    /// Goes where a My Home Assistant link (`https://my.home-assistant.io/redirect/<key>`) leads on
    /// this server, in the app's own pages. `false` for an address that is not such a link.
    @discardableResult
    func open(myLink url: URL) -> Bool {
        guard let link = MyLink(url: url) else {
            return false
        }
        viewModel.router.open(address: DashboardsRoute.myLink(link).address)
        return true
    }

    /// Goes back to the page the app was on when it was last closed, which nobody asked for just
    /// now: one the app does not draw leaves it on the page it opens on, without a word.
    func restore(address: String) {
        guard !Self.isRoot(address) else {
            return
        }
        viewModel.router.restore(address: address)
    }

    func navigateToRoot() {
        showRoot()
    }

    func refresh() {
        Task {
            await viewModel.reload()
        }
    }

    func dismissOverlayController(animated: Bool, completion: (() -> Void)?) {
        // What this frontend presented goes on its own, leaving what it was presented over (an
        // entity's details) in place. With nothing of its own up, everything over the pages goes.
        if let overlay = overlayedController {
            overlay.dismiss(animated: animated, completion: completion)
            return
        }
        guard let root = presentationWindow?.rootViewController, root.presentedViewController != nil else {
            completion?()
            return
        }
        root.dismiss(animated: animated, completion: completion)
    }

    func presentOverlayController(controller: UIViewController, animated: Bool) {
        var presenter = presentationWindow?.rootViewController
        while let presented = presenter?.presentedViewController {
            presenter = presented
        }
        presentedOverlay = controller
        presenter?.present(controller, animated: animated)
    }

    /// What this frontend presented over the pages and is still up.
    var overlayedController: UIViewController? {
        presentedOverlay?.presentingViewController == nil ? nil : presentedOverlay
    }

    /// Whether an address names no page: the server's own address, which is wherever it opens.
    static func isRoot(_ address: String) -> Bool {
        let page = address.prefix { $0 != "?" && $0 != "#" }
        return page.isEmpty || page == "/"
    }

    /// The address a URL of the server's names: its path, with its query.
    static func address(of url: URL) -> String {
        guard let query = url.query, !query.isEmpty else {
            return url.path
        }
        return "\(url.path)?\(query)"
    }
}
