import SwiftUI
import UIKit

/// Presents the system share sheet from the top-most view controller, anchored on the view it is
/// the background of: hosted in a SwiftUI `.sheet`, it comes up empty the first time.
struct DashboardShareSheetPresenter: UIViewRepresentable {
    @Binding var item: DashboardShareItem?
    let onDismiss: (() -> Void)?

    func makeUIView(context: Context) -> UIView {
        let view = UIView(frame: .zero)
        view.isUserInteractionEnabled = false
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {
        context.coordinator.present(item, from: view, clear: { item = nil }, onDismiss: onDismiss)
    }

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    final class Coordinator {
        private var presentedID: UUID?

        func present(
            _ item: DashboardShareItem?,
            from view: UIView,
            clear: @escaping () -> Void,
            onDismiss: (() -> Void)?
        ) {
            guard let item else {
                presentedID = nil
                return
            }
            guard presentedID != item.id else { return }
            presentedID = item.id

            DispatchQueue.main.async { [weak self] in
                guard var presenter = view.window?.rootViewController else { return }
                while let presented = presenter.presentedViewController {
                    presenter = presented
                }
                self?.presentActivity(for: item, on: presenter, anchor: view, clear: clear, onDismiss: onDismiss)
            }
        }

        func presentActivity(
            for item: DashboardShareItem,
            on presenter: UIViewController,
            anchor: UIView,
            clear: @escaping () -> Void,
            onDismiss: (() -> Void)?
        ) {
            let controller = UIActivityViewController(activityItems: item.items, applicationActivities: nil)
            controller.popoverPresentationController?.sourceView = anchor
            controller.popoverPresentationController?.sourceRect = anchor.bounds
            controller.completionWithItemsHandler = { [weak self] _, _, _, _ in
                self?.presentedID = nil
                clear()
                onDismiss?()
            }
            presenter.present(controller, animated: true)
        }
    }
}
