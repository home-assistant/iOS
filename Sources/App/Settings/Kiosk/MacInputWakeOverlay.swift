import SwiftUI
import UIKit

struct MacInputWakeOverlay: UIViewRepresentable {
    let onWake: () -> Void

    func makeUIView(context: Context) -> UIView {
        let view = MacInputWakeView()
        view.onWake = onWake
        return view
    }

    func updateUIView(_ uiView: UIView, context: Context) {
        (uiView as? MacInputWakeView)?.onWake = onWake
    }
}

#Preview {
    MacInputWakeOverlay(onWake: {})
}
