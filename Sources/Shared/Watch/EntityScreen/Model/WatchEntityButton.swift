import Foundation
import SwiftUI

/// A button in one of the screen's corners, or the text button at its bottom edge.
public struct WatchEntityButton: Equatable {
    public var symbol: WatchEntitySymbol
    /// What VoiceOver reads, and what a text button says.
    public var title: String
    /// Whether it is filled: oscillation is on, tilt is what the screen moves.
    public var isOn: Bool
    public var isEnabled: Bool
    public var action: WatchEntityAction

    public init(
        symbol: WatchEntitySymbol,
        title: String,
        isOn: Bool = false,
        isEnabled: Bool = true,
        action: WatchEntityAction
    ) {
        self.symbol = symbol
        self.title = title
        self.isOn = isOn
        self.isEnabled = isEnabled
        self.action = action
    }
}
