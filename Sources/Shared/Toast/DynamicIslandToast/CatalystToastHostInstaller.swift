#if targetEnvironment(macCatalyst)
import SwiftUI
import UIKit

@available(iOS 18, macOS 15, *)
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

    static func dismantleUIView(_ uiView: UIView, coordinator: CatalystToastHostCoordinator) {
        coordinator.detach()
    }

    func makeCoordinator() -> CatalystToastHostCoordinator {
        CatalystToastHostCoordinator()
    }
}

@available(iOS 18, macOS 15, *)
#Preview {
    Color.clear
        .background(CatalystToastHostInstaller(isPresenting: false))
}
#endif
