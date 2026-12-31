import Foundation
import SwiftUI

/// A screen that is a picture from edge to edge, with a line or two over it.
public struct WatchEntityPicture: Equatable {
    /// Where the picture is read from, relative to the server. The watch fetches it.
    public var path: String?
    /// Drawn large and faint while there is no picture.
    public var icon: MaterialDesignIcons?
    public var title: String?
    public var subtitle: String?
    /// 0...1 through what is playing.
    public var progress: Double?
    /// The colour behind the icon while there is no picture.
    public var color: Color

    public init(
        path: String? = nil,
        icon: MaterialDesignIcons? = nil,
        title: String? = nil,
        subtitle: String? = nil,
        progress: Double? = nil,
        color: Color
    ) {
        self.path = path
        self.icon = icon
        self.title = title
        self.subtitle = subtitle
        self.progress = progress
        self.color = color
    }
}
