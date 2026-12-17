#if os(iOS)
import UIKit

/// Plays a haptic with the system's feedback generators: what the design system does on its own,
/// before an app hands ``HADesignSystemEnvironment`` a player of its own.
enum HAHapticPlayer {
    /// Called from the main thread, where every control's gesture runs.
    static func play(_ haptic: HAHaptic) {
        MainActor.assumeIsolated {
            playOnMain(haptic)
        }
    }

    @MainActor
    private static func playOnMain(_ haptic: HAHaptic) {
        switch haptic {
        case .tap, .toggle:
            UIImpactFeedbackGenerator(style: .light).impactOccurred()
        case .step:
            UISelectionFeedbackGenerator().selectionChanged()
        case .limit:
            UIImpactFeedbackGenerator(style: .rigid).impactOccurred()
        case .success:
            UINotificationFeedbackGenerator().notificationOccurred(.success)
        case .failure:
            UINotificationFeedbackGenerator().notificationOccurred(.error)
        case .warning:
            UINotificationFeedbackGenerator().notificationOccurred(.warning)
        }
    }
}
#endif
