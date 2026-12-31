import Foundation
import SwiftUI

/// A screen that is one large button on the entity's colour: start or pause a vacuum, press a
/// button, activate a scene, run a script.
public struct WatchEntityBigButton: Equatable {
    public var symbol: WatchEntitySymbol
    public var title: String
    public var caption: String?
    public var color: Color
    /// Whether a ring runs around the button: something is in progress.
    public var isRunning: Bool
    public var action: WatchEntityAction?

    public init(
        symbol: WatchEntitySymbol,
        title: String,
        caption: String? = nil,
        color: Color,
        isRunning: Bool = false,
        action: WatchEntityAction? = nil
    ) {
        self.symbol = symbol
        self.title = title
        self.caption = caption
        self.color = color
        self.isRunning = isRunning
        self.action = action
    }
}
