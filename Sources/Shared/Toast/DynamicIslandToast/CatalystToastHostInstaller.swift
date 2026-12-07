#if targetEnvironment(macCatalyst)
import SwiftUI
import UIKit

@available(iOS 18, *)
struct CatalystToastHostInstaller: UIViewRepresentable {
    let isPresenting: Bool

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false
        context.coordinator.setPresenting(isPresenting)
        DispatchQueue.main.async {
            context.coordinator.attach(to: view.window)
        }
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        context.coordinator.setPresenting(isPresenting)
        DispatchQueue.main.async {
            context.coordinator.attach(to: uiView.window)
        }
    }

    static func dismantleUIView(_ uiView: UIView, coordinator: Coordinator) {
        coordinator.detach()
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    /// Hosts the toast directly as a top-level subview of the Catalyst `UIWindow` with an elevated
    /// `layer.zPosition`, so toasts stay visible above `.overFullScreen` camera overlays and sheets
    /// even when those views are presented right after `ToastPresenter.shared.show(...)` (e.g.
    /// `kiosk_show_camera`), without relying on a second `UIWindow`.
    final class Coordinator {
        private static let hideDelay: TimeInterval = 0.6
        private static let overlayZPosition: CGFloat = 10_000

        private weak var window: UIWindow?
        private var hostingController: UIHostingController<ToastWindowContent>?
        private var isPresenting = false
        private var hideWorkItem: DispatchWorkItem?

        func attach(to window: UIWindow?) {
            guard let window else { return }
            if self.window !== window {
                detach()
                self.window = window

                let hostingController = UIHostingController(rootView: ToastWindowContent())
                hostingController.view.backgroundColor = .clear
                hostingController.view.isUserInteractionEnabled = false
                hostingController.view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
                hostingController.view.frame = window.bounds
                hostingController.view.layer.zPosition = Self.overlayZPosition
                hostingController.view.isHidden = !isPresenting
                window.addSubview(hostingController.view)
                self.hostingController = hostingController
            }
            if isPresenting, let hostView = hostingController?.view {
                hostView.frame = window.bounds
                window.bringSubviewToFront(hostView)
            }
        }

        func setPresenting(_ presenting: Bool) {
            hideWorkItem?.cancel()
            hideWorkItem = nil

            guard !presenting else {
                isPresenting = true
                if let hostView = hostingController?.view, let window {
                    hostView.frame = window.bounds
                    hostView.isHidden = false
                    window.bringSubviewToFront(hostView)
                }
                return
            }

            guard isPresenting else { return }

            let hideWorkItem = DispatchWorkItem { [weak self] in
                self?.isPresenting = false
                self?.hostingController?.view.isHidden = true
            }
            self.hideWorkItem = hideWorkItem
            DispatchQueue.main.asyncAfter(deadline: .now() + Self.hideDelay, execute: hideWorkItem)
        }

        func detach() {
            hideWorkItem?.cancel()
            hideWorkItem = nil
            hostingController?.view.removeFromSuperview()
            hostingController = nil
            window = nil
        }
    }
}

@available(iOS 18, *)
#Preview {
    Color.clear
        .background(CatalystToastHostInstaller(isPresenting: false))
}
#endif
