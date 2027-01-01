import Shared
#if os(iOS)
import UIKit
#endif

extension MaterialDesignIcons {
    /// The icon of a settings row, in the tint of where it is shown.
    func settingsIcon() -> UIImage {
        #if os(macOS)
        image(ofSize: CGSize(width: 20, height: 20), color: .black).withRenderingMode(.alwaysTemplate)
        #else
        settingsIcon(for: .current)
        #endif
    }
}
