import Shared
#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// What the app's own screens are presented over: the web frontend, or, with the App Labs native
/// home on, the app's own pages. The camera player, the "Add to" screens and the deep link sheet
/// only need this much of whichever is on screen.
protocol AppOverlayPresenter: AnyObject {
    var server: Server { get }
    var cameraOverlayPresenter: CameraOverlayPresenter { get }
    /// What is presented over the frontend right now, if anything.
    var overlayedController: PlatformViewController? { get }
    /// The window the frontend is in.
    var presentationWindow: PlatformWindow? { get }
    func presentOverlayController(controller: PlatformViewController, animated: Bool)
    func dismissOverlayController(animated: Bool, completion: (() -> Void)?)
}

extension AppOverlayPresenter {
    /// The native home shares the iOS player. Mac web views supply their window's presenter.
    var cameraOverlayPresenter: CameraOverlayPresenter { .shared }
}
