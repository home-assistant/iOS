#if os(macOS)
import AppKit

extension NSApplication {
    /// The app's own windows, without the status item, menus and panels.
    var normalAppWindows: [NSWindow] {
        windows.filter { window in
            window.level == .normal &&
                window.canBecomeKey
        }
    }
}
#endif
