import SwiftUI
import UIKit

/// Reports the window a SwiftUI view is in, for what has to be presented with UIKit over it.
struct WindowReader: UIViewRepresentable {
    let onWindow: (UIWindow?) -> Void

    func makeUIView(context: Context) -> ReaderView {
        let view = ReaderView()
        view.isUserInteractionEnabled = false
        view.onWindow = onWindow
        return view
    }

    func updateUIView(_ view: ReaderView, context: Context) {
        view.update(onWindow: onWindow)
    }

    final class ReaderView: UIView {
        var onWindow: ((UIWindow?) -> Void)?

        /// Takes a new callback, and tells it the window the view is already in: whoever it reports
        /// to may be new (a frontend made after the view moved to its window) and know of none.
        func update(onWindow: @escaping (UIWindow?) -> Void) {
            self.onWindow = onWindow
            if let window {
                onWindow(window)
            }
        }

        override func didMoveToWindow() {
            super.didMoveToWindow()
            onWindow?(window)
        }
    }
}

#Preview {
    Color.clear
        .background(WindowReader { _ in })
}
