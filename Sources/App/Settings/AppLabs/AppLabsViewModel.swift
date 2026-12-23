import Foundation
import Shared

/// Turns App Labs features on and off from their switches. Native Home is only turned on once the user
/// has read its warning and confirmed it; turning it off, or any other feature on or off, needs no
/// confirmation.
@MainActor
final class AppLabsViewModel: ObservableObject {
    /// Whether the Native Home warning is on screen. Dismissing it any way but its confirm button leaves
    /// Native Home off.
    @Published var isShowingNativeHomeWarning = false

    private let store: (AppLabsFeature, Bool) -> Void

    /// `store` writes a feature's new state; injectable so tests can see what was stored.
    init(store: @escaping (AppLabsFeature, Bool) -> Void = { feature, isEnabled in feature.isEnabled = isEnabled }) {
        self.store = store
    }

    func setEnabled(_ isEnabled: Bool, for feature: AppLabsFeature) {
        if isEnabled, feature == .nativeHome {
            isShowingNativeHomeWarning = true
        } else {
            store(feature, isEnabled)
        }
    }

    func confirmNativeHome() {
        isShowingNativeHomeWarning = false
        store(.nativeHome, true)
    }

    func cancelNativeHome() {
        isShowingNativeHomeWarning = false
    }
}
