import SwiftUI
#if os(macOS)
import AppKit
#else
import UIKit
#endif

#if os(macOS)
struct MacInputWakeOverlay: NSViewRepresentable {
    let onWake: () -> Void

    func makeNSView(context: Context) -> MacInputWakeView {
        let view = MacInputWakeView()
        view.onWake = onWake
        return view
    }

    func updateNSView(_ nsView: MacInputWakeView, context: Context) {
        nsView.onWake = onWake
    }
}
#else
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
#endif

#Preview {
    MacInputWakeOverlay(onWake: {})
}
