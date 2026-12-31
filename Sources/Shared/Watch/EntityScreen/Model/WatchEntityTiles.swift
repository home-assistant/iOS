import Foundation
import SwiftUI

/// A state and a few large choices under it: a disarmed alarm and the ways to arm it.
public struct WatchEntityTiles: Equatable {
    public struct Tile: Equatable, Identifiable {
        public var id: String
        public var icon: MaterialDesignIcons
        public var title: String
        public var action: WatchEntityAction

        public init(id: String, icon: MaterialDesignIcons, title: String, action: WatchEntityAction) {
            self.id = id
            self.icon = icon
            self.title = title
            self.action = action
        }
    }

    public var title: String
    public var tiles: [Tile]
    public var color: Color

    public init(title: String, tiles: [Tile], color: Color) {
        self.title = title
        self.tiles = tiles
        self.color = color
    }
}
