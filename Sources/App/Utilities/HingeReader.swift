#if !os(macOS)
import Shared
import SwiftUI
import UIKit

/// Reports this device's hinge into `Current.hinge`, which is where the hinge sensors read it from.
///
/// It belongs behind the frontend's screen, whether that shows the web frontend or the app's own pages,
/// so updates keep arriving while a sheet is presented over it. The handler runs once with the initial
/// state as soon as the interaction is attached, so a device with no hinge reports `nil` straight away.
struct HingeReader: UIViewRepresentable {
    var interactionClassName = HingeInteractionFactory.interactionClassName

    func makeUIView(context: Context) -> UIView {
        let view = UIView()
        view.isUserInteractionEnabled = false
        if Current.hinge.isSupported, let interaction = HingeInteractionFactory.makeInteraction(
            className: interactionClassName,
            onUpdate: { Current.hinge.setState($0) }
        ) {
            view.addInteraction(interaction)
        }
        return view
    }

    func updateUIView(_ view: UIView, context: Context) {}
}

#Preview {
    Text("Reports the hinge")
        .background(HingeReader())
}
#endif
