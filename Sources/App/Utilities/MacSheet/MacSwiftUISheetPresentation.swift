#if os(macOS)
import AppKit
import Combine

/// One screen shown through `NSViewController.presentSheet(_:)`: the controller it was handed over in, the
/// hidden host that presents it and the model that closes it.
final class MacSwiftUISheetPresentation {
    /// The controller the screen arrived in. It is never put on screen itself; it stands for the sheet in
    /// code that tracks what is presented.
    let carrier: NSViewController
    let model: MacSwiftUISheetModel
    let host: NSViewController
    /// The controller SwiftUI hosts the screen in, once the sheet is up.
    weak var contentController: NSViewController?
    /// Keeps a sheet that covers its window as large as the window.
    private var windowResize: AnyCancellable?

    init(carrier: NSViewController, model: MacSwiftUISheetModel, host: NSViewController) {
        self.carrier = carrier
        self.model = model
        self.host = host
    }

    func cover(_ window: NSWindow) {
        model.size = window.contentLayoutRect.size
        windowResize = NotificationCenter.default.publisher(for: NSWindow.didResizeNotification, object: window)
            .sink { [weak model, weak window] _ in
                guard let model, let window else { return }
                model.size = window.contentLayoutRect.size
            }
    }
}
#endif
