import SwiftUI

extension Domain {
    /// How far the corners of an entity's picture are rounded when a tile shows it in place of
    /// its icon. The frontend makes pictures rounded squares, shows an update's logo whole, and
    /// cuts little off what a player shows, which is often words.
    var tilePictureCornerRadius: CGFloat {
        switch self {
        case .update: .zero
        case .mediaPlayer: DesignSystem.CornerRadius.half
        default: DesignSystem.CornerRadius.oneAndHalf
        }
    }
}
