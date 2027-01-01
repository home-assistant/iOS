import Foundation
import HAKit

public extension HAEntity {
    /// Whether the entity's screen on the watch can do more than the tap on its row, which turns it
    /// on or off: dim a light, position a cover or a valve, set a fan's speed or a humidifier's
    /// target. A row of such an entity toggles from its icon and opens the screen from its body.
    var hasWatchControls: Bool {
        switch Domain(rawValue: domain) {
        case .light:
            return LightCapabilities(entity: self).hasAdjustableControls
        case .cover:
            return CoverCapabilities(entity: self).hasAdjustableControls
        case .fan:
            return FanCapabilities(entity: self).hasAdjustableControls
        case .humidifier:
            // Every humidifier has a target humidity.
            return true
        case .valve:
            let features = (attributes.dictionary["supported_features"] as? Int) ?? 0
            return ValveFeature.setPosition.isSupported(by: features) || ValveFeature.stop.isSupported(by: features)
        default:
            return false
        }
    }
}
