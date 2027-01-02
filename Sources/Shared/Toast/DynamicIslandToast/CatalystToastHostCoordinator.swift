#if targetEnvironment(macCatalyst)
import SwiftUI
import UIKit

/// Hosts the toast directly as a top-level subview of the Catalyst `UIWindow` with an elevated
/// `layer.zPosition`, so toasts stay visible above `.overFullScreen` camera overlays and sheets
/// even when those views are presented right after `ToastPresenter.shared.show(...)` (e.g.
/// `kiosk_show_camera`), without relying on a second `UIWindow`.
@available(iOS 18, macOS 15, *)
final class CatalystToastHostCoordinator {
    private static let hideDelay: TimeInterval = 0.6
    private static let overlayZPosition: CGFloat = 10000

    private weak var window: UIWindow?
    private var containerView: PassThroughHostView?
    private var hostingController: UIHostingController<ToastWindowContent>?
    private var isPresenting = false
    private var hideWorkItem: DispatchWorkItem?

    func attach(to window: UIWindow?) {
        guard let window else { return }
        if self.window !== window {
            detach()
            self.window = window

            let containerView = PassThroughHostView(frame: window.bounds)
            containerView.backgroundColor = .clear
            containerView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            containerView.layer.zPosition = Self.overlayZPosition
            containerView.isHidden = !isPresenting

            let hostingController = UIHostingController(rootView: ToastWindowContent())
            hostingController.view.backgroundColor = .clear
            hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
            hostingController.view.frame = containerView.bounds

            containerView.addSubview(hostingController.view)
            window.addSubview(containerView)

            self.containerView = containerView
            self.hostingController = hostingController
        }
        if isPresenting, let containerView {
            containerView.frame = window.bounds
            window.bringSubviewToFront(containerView)
        }
    }

    func setPresenting(_ presenting: Bool) {
        hideWorkItem?.cancel()
        hideWorkItem = nil

        guard !presenting else {
            isPresenting = true
            if let containerView, let window {
                containerView.frame = window.bounds
                containerView.isHidden = false
                window.bringSubviewToFront(containerView)
            }
            return
        }

        guard isPresenting else { return }

        let hideWorkItem = DispatchWorkItem { [weak self] in
            self?.isPresenting = false
            self?.containerView?.isHidden = true
        }
        self.hideWorkItem = hideWorkItem
        DispatchQueue.main.asyncAfter(deadline: .now() + Self.hideDelay, execute: hideWorkItem)
    }

    func detach() {
        hideWorkItem?.cancel()
        hideWorkItem = nil
        containerView?.removeFromSuperview()
        containerView = nil
        hostingController = nil
        window = nil
    }

    /// Passes through all pointer events outside interactive or persistent toasts, matching
    /// `ToastWindow`'s hit-testing behavior on iOS.
    private final class PassThroughHostView: UIView {
        override func hitTest(_ point: CGPoint, with event: UIEvent?) -> UIView? {
            let windowPoint = convert(point, to: nil)
            guard ToastPresenter.shared.acceptsTouch(at: windowPoint) else { return nil }
            let hit = super.hitTest(point, with: event)
            return hit === self ? nil : hit
        }
    }
}
#endif
