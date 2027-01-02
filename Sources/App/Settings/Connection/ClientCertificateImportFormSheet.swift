import Shared
import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

#if os(macOS)
/// Presents the client certificate import while `request` is set, and takes it down once the request is
/// answered.
struct ClientCertificateImportFormSheet: NSViewControllerRepresentable {
    let request: OnboardingClientCertificateRequest?

    final class Coordinator {
        /// Only this sheet is dismissed: the presenting controller may be showing something else.
        weak var presented: NSViewController?
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeNSViewController(context: Context) -> NSViewController {
        let controller = NSViewController()
        controller.view = NSView()
        return controller
    }

    func updateNSViewController(_ controller: NSViewController, context: Context) {
        let coordinator = context.coordinator
        if let request, coordinator.presented == nil {
            let sheet = NavigationView {
                ClientCertificateOnboardingView(onImport: request.complete(with:), onCancel: request.cancel)
            }.embeddedInHostingController()
            coordinator.presented = sheet
            DispatchQueue.main.async { controller.presentSheet(sheet) }
        } else if request == nil, let presented = coordinator.presented {
            coordinator.presented = nil
            DispatchQueue.main.async { presented.dismissSheet() }
        }
    }
}
#else
/// Presents the client certificate import as a sheet of the window while `request` is set, and dismisses
/// it once the request is answered. Used on Mac Catalyst, where SwiftUI sheet content doesn't receive
/// mouse events reliably; the web view presents the same import this way.
struct ClientCertificateImportFormSheet: UIViewControllerRepresentable {
    let request: OnboardingClientCertificateRequest?

    final class Coordinator {
        /// Only this sheet is dismissed: the presenting controller may be showing something else.
        weak var presented: UIViewController?
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIViewController(context: Context) -> UIViewController {
        UIViewController()
    }

    func updateUIViewController(_ controller: UIViewController, context: Context) {
        let coordinator = context.coordinator
        if let request, coordinator.presented == nil {
            let sheet = UIHostingController(rootView: NavigationView {
                ClientCertificateOnboardingView(onImport: request.complete(with:), onCancel: request.cancel)
            }.navigationViewStyle(.stack))
            sheet.modalPresentationStyle = .formSheet
            sheet.isModalInPresentation = true
            controller.present(sheet, animated: true)
            coordinator.presented = sheet
        } else if request == nil, let presented = coordinator.presented {
            presented.dismiss(animated: true)
            coordinator.presented = nil
        }
    }
}
#endif

#Preview {
    ClientCertificateImportFormSheet(request: nil)
}
