import Shared
import SwiftUI
import UIKit

final class CameraOverlayPresenter {
    static let shared = CameraOverlayPresenter()

    struct Camera: Equatable {
        let entityId: String
        let serverIdentifier: Identifier<Server>
    }

    private(set) var displayedCamera: Camera?
    private weak var overlayController: UIViewController?
    private weak var outgoingOverlayController: UIViewController?
    /// Set from `show` until the overlay has appeared: the web view presents on a later turn of the main
    /// queue, so for a moment the overlay exists without being on screen.
    private var isPresenting = false
    private var hideWhenPresented = false
    private var dismissingOverlay: ObjectIdentifier?
    private var pendingShow: (() -> Void)?
    private let kiosk: KioskModeManager?

    init(kiosk: KioskModeManager? = Current.kiosk) {
        self.kiosk = kiosk
    }

    /// Whether `camera` is on display, or about to be while its presentation is still in flight.
    ///
    /// Decided from the presenter's own record rather than from what the web view reports as its presented
    /// controller: that comparison is false while the presentation is pending, and whenever the web view
    /// controller has been replaced underneath the overlay, which made a repeated show command tear the
    /// camera down and present it again.
    func isDisplaying(_ camera: Camera) -> Bool {
        displayedCamera == camera && overlayController != nil && dismissingOverlay == nil
    }

    func owns(_ controller: UIViewController) -> Bool {
        overlayController === controller || outgoingOverlayController === controller
    }

    func show(
        entityId: String,
        server: Server,
        cameraName: String? = nil,
        on webViewController: WebViewControllerProtocol,
        preservingPresentedUI: Bool = false
    ) {
        precondition(Thread.isMainThread)
        let camera = Camera(entityId: entityId, serverIdentifier: server.identifier)

        if (dismissingOverlay != nil && webViewController.overlayedController != nil)
            || (preservingPresentedUI && isPresenting && overlayController != nil && !isDisplaying(camera)) {
            pendingShow = { [weak self, weak webViewController] in
                guard let webViewController else { return }
                self?.show(
                    entityId: entityId, server: server, cameraName: cameraName, on: webViewController,
                    preservingPresentedUI: preservingPresentedUI
                )
            }
            return
        }
        dismissingOverlay = nil

        guard !isDisplaying(camera) else {
            pendingShow = nil
            Current.Log.info("Camera \(entityId) is already on display, ignoring show request")
            return
        }

        // This show supersedes anything still waiting on an earlier dismissal; left in place, that stale
        // request would present its camera when this overlay is eventually dismissed.
        pendingShow = nil

        let controller = CameraPlayerView(
            server: server,
            cameraEntityId: entityId,
            cameraName: cameraName,
            onCameraChange: overlayDidSwitchCamera(to:)
        )
        .embeddedInHostingController { CameraOverlayHostingController(rootView: $0) }
        controller.onAppear = { [weak self, weak controller] in
            guard let controller else { return }
            self?.overlayDidAppear(controller)
        }
        controller.onDismiss = { [weak self, weak controller] in
            guard let controller else { return }
            self?.overlayDidDisappear(controller)
        }
        controller.modalPresentationStyle = .overFullScreen
        controller.modalPresentationCapturesStatusBarAppearance = true

        let previousOverlay = overlayController
        let previousCamera = displayedCamera
        overlayController = controller
        displayedCamera = camera
        isPresenting = true
        hideWhenPresented = false
        kiosk?.setCameraOverlayVisible(true)
        if preservingPresentedUI {
            // Until dismissal finishes, the window may still report this as its presented modal.
            outgoingOverlayController = previousOverlay
            webViewController.presentDashboardCamera(
                controller,
                replacing: previousOverlay,
                shouldPresent: { [weak self, weak controller] in
                    guard let self, let controller, overlayController === controller else { return false }
                    return !hideWhenPresented
                }
            ) { [weak self, weak controller, weak previousOverlay, weak webViewController] in
                guard let self, let controller, overlayController === controller else { return }
                clearState()
                if let previousOverlay,
                   previousOverlay.presentingViewController != nil || webViewController?
                   .dashboardModal === previousOverlay {
                    overlayController = previousOverlay
                    displayedCamera = previousCamera
                }
                showPendingCamera()
            }
        } else {
            webViewController.presentOverlayController(controller: controller, animated: true)
        }
    }

    /// Shows a camera from a deep link, on the server it names, or on the one the web view is showing
    /// when it names none the app knows.
    func show(entityId: String, serverId: String?, on webViewController: WebViewControllerProtocol) {
        let server = Current.servers.all.first(where: { $0.identifier.rawValue == serverId })
            ?? webViewController.server
        show(entityId: entityId, server: server, on: webViewController)
    }

    func hide(on webViewController: WebViewControllerProtocol) {
        precondition(Thread.isMainThread)
        pendingShow = nil
        guard let overlayController else {
            Current.Log.info("No camera is on display, ignoring hide request")
            clearState()
            return
        }

        if isPresenting {
            // Not on screen yet; it comes down as soon as it has appeared (see `overlayDidAppear`).
            Current.Log.info("Camera overlay is still being presented, hiding it once it has appeared")
            hideWhenPresented = true
            return
        }

        let identifier = ObjectIdentifier(overlayController)
        guard dismissingOverlay != identifier else { return }
        dismissingOverlay = identifier
        if webViewController.overlayedController === overlayController {
            webViewController.dismissOverlayController(animated: true) { [weak self] in
                self?.dismissalDidFinish(identifier)
            }
        } else {
            // The web view no longer counts the overlay as its own (it was replaced underneath, or something
            // was presented between them), yet the camera is still on screen: take it down directly rather
            // than treating the command as having nothing to do.
            Current.Log.info("Camera overlay is not the web view's presented controller, dismissing it directly")
            dismissDirectly(overlayController)
        }
    }

    /// Called by the hosting controller once the overlay is on screen.
    func overlayDidAppear(_ controller: UIViewController) {
        guard controller === overlayController else { return }
        outgoingOverlayController = nil
        isPresenting = false
        if hideWhenPresented {
            hideWhenPresented = false
            dismissingOverlay = ObjectIdentifier(controller)
            dismissDirectly(controller)
        } else {
            showPendingCamera()
        }
    }

    /// Called by the hosting controller when the overlay has been dismissed.
    func overlayDidDisappear(_ controller: UIViewController) {
        // Only the overlay on record matters: a replaced one going away must not clear its successor.
        guard controller === overlayController else { return }
        clearState()
    }

    /// Called when the picker inside the overlay switches to another camera, so a later show command for
    /// that camera is ignored and one for the camera it replaced is not.
    func overlayDidSwitchCamera(to entityId: String) {
        guard overlayController != nil, let serverIdentifier = displayedCamera?.serverIdentifier else { return }
        displayedCamera = Camera(entityId: entityId, serverIdentifier: serverIdentifier)
    }

    private func dismissDirectly(_ controller: UIViewController) {
        let identifier = ObjectIdentifier(controller)
        (controller.presentingViewController ?? controller).dismiss(animated: true) { [weak self] in
            self?.dismissalDidFinish(identifier)
        }
    }

    private func dismissalDidFinish(_ identifier: ObjectIdentifier) {
        guard dismissingOverlay == identifier else { return }
        dismissingOverlay = nil
        clearState()
        showPendingCamera()
    }

    private func showPendingCamera() {
        let deferredShow = pendingShow
        pendingShow = nil
        deferredShow?()
    }

    private func clearState() {
        overlayController = nil
        outgoingOverlayController = nil
        displayedCamera = nil
        isPresenting = false
        hideWhenPresented = false
        kiosk?.setCameraOverlayVisible(false)
    }
}
