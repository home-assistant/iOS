import Foundation
import Shared

/// Stands in for the macOS status item's callback, recording what a menu item asked of it.
final class SpyStatusItemCallbackInfo: NSObject, MacBridgeStatusItemCallbackInfo {
    var isActive = false
    var hasWindows = false
    private(set) var activations = 0
    private(set) var deactivations = 0
    private(set) var terminations = 0

    func activate() { activations += 1 }
    func deactivate() { deactivations += 1 }
    func terminate() { terminations += 1 }
}
