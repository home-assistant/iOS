import SwiftUI
import WatchKit

/// The system's volume control, for the sound of a camera's stream: the Digital Crown turns the
/// watch's volume up and down, and the control shows where it is.
///
/// It takes the crown as soon as it is on screen. Nothing else on a camera's screen needs it.
struct WatchCameraVolumeControl: WKInterfaceObjectRepresentable {
    func makeWKInterfaceObject(context: Context) -> WKInterfaceVolumeControl {
        let control = WKInterfaceVolumeControl(origin: .local)
        control.setTintColor(.white)
        return control
    }

    func updateWKInterfaceObject(_ control: WKInterfaceVolumeControl, context: Context) {
        // Asked for on every update rather than once: the control cannot take the crown before it is
        // in the hierarchy, and loses it when something is presented over the screen.
        DispatchQueue.main.async {
            control.focus()
        }
    }
}

#Preview {
    WatchCameraVolumeControl()
}
