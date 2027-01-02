#if !os(macOS)
import Foundation

extension CarPlayCamerasTemplate {
    /// - Parameter isOpened: whether the tab is on screen from the start.
    static func build(isOpened: Bool) -> CarPlayCamerasTemplate {
        CarPlayCamerasTemplate(viewModel: .init(isOpened: isOpened))
    }
}
#endif
