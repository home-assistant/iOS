import Combine
import UIKit

/// Whether the Apple TV itself is light or dark, followed as it changes: it can turn dark by itself in the
/// evening.
///
/// SwiftUI's own `colorScheme` says how the app is drawn, which the app decides; the scene it is in still
/// says what the system wants.
@MainActor
final class TVSystemAppearance: ObservableObject {
    @Published private(set) var isDark = UIScreen.main.traitCollection.userInterfaceStyle != .light

    private weak var scene: UIWindowScene?

    /// Follows the scene the app is in, once there is one.
    func follow() {
        guard scene == nil,
              let scene = UIApplication.shared.connectedScenes.lazy.compactMap({ $0 as? UIWindowScene }).first else {
            return
        }
        self.scene = scene
        update(scene.traitCollection)
        scene.registerForTraitChanges([UITraitUserInterfaceStyle.self]) { [weak self] (scene: UIWindowScene, _) in
            self?.update(scene.traitCollection)
        }
    }

    private func update(_ traits: UITraitCollection) {
        let isDark = traits.userInterfaceStyle != .light
        if isDark != self.isDark {
            self.isDark = isDark
        }
    }
}
