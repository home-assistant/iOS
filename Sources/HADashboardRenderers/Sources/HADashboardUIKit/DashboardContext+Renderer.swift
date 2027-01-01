import SwiftUI
import UIKit

public extension DashboardContext {
    /// Connects the context to this renderer: a change of states is animated, and a tap that
    /// acts is felt. Called once by whoever makes a context to draw with these views.
    func connectRenderer() {
        states.transaction = { isFirstStates, change in
            withAnimation(
                DashboardStateAnimation.animation(
                    isFirstStates: isFirstStates,
                    reducesMotion: UIAccessibility.isReduceMotionEnabled
                ),
                change
            )
        }
        feedback = { feedback in
            switch feedback {
            case .tap: HADesignSystemEnvironment.current.playHaptic(.tap)
            case .warning: HADesignSystemEnvironment.current.playHaptic(.warning)
            case .failure: HADesignSystemEnvironment.current.playHaptic(.failure)
            }
        }
    }

    /// Fetches a picture from the server, ready to draw.
    internal func loadImage(_ source: DashboardImageSource) async -> UIImage? {
        await loadImageData(source).flatMap(UIImage.init(data:))
    }
}
