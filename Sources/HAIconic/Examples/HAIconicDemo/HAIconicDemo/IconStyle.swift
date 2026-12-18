import SwiftUI
import UIKit

/// The size and colour every icon in the demo is drawn at, shared by both tabs.
struct IconStyle: Equatable {
    static let sizes: ClosedRange<CGFloat> = 12 ... 96

    /// The primary colour of the Home Assistant frontend, readable in light and dark mode.
    static let homeAssistantBlue = Color(red: 3 / 255, green: 169 / 255, blue: 244 / 255)

    var side: CGFloat = 32
    var color: Color = Self.homeAssistantBlue

    var size: CGSize {
        CGSize(width: side, height: side)
    }

    var uiColor: UIColor {
        UIColor(color)
    }
}
