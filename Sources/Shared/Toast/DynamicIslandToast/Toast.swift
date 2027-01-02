import SFSafeSymbols
import SwiftUI

@available(iOS 18, macOS 15, *)
public struct Toast {
    /// How long a toast stays and how it goes away.
    public enum Style {
        /// Dismissed after the duration it is shown with, or by whatever shows it.
        case standard
        /// Stays until the user deals with it: taps it, swipes it up into the Dynamic Island, or, on Mac,
        /// clicks its close button. A standard toast shown meanwhile covers it only for its own duration.
        case persistent
    }

    private(set) var id: String
    public var symbol: SFSymbol
    public var symbolFont: Font
    public var symbolForegroundStyle: (Color, Color)

    public var title: String
    public var message: String

    /// What tapping the toast does. A toast without one lets every touch through to the app beneath.
    public var action: (@MainActor () -> Void)?
    /// The link shown under the message of a toast with an action ("Learn more"), telling the user it
    /// can be tapped.
    public var actionTitle: String?

    public var style: Style

    /// A toast with an action is taller: its message gets a second line, with the action's link below.
    var hasActionLink: Bool {
        action != nil && actionTitle != nil
    }

    public init(
        id: String = UUID().uuidString,
        symbol: SFSymbol,
        symbolFont: Font = .system(size: 35),
        symbolForegroundStyle: (Color, Color),
        title: String,
        message: String,
        action: (@MainActor () -> Void)? = nil,
        actionTitle: String? = nil,
        style: Style = .standard
    ) {
        self.id = id
        self.symbol = symbol
        self.symbolFont = symbolFont
        self.symbolForegroundStyle = symbolForegroundStyle
        self.title = title
        self.message = message
        self.action = action
        self.actionTitle = actionTitle
        self.style = style
    }

    public static var example1: Toast {
        Toast(
            symbol: .checkmarkSealFill,
            symbolFont: .system(size: 35),
            symbolForegroundStyle: (.white, .green),
            title: "Transaction Success!",
            message: "Your transaction with iJustine is complete"
        )
    }

    public static var example2: Toast {
        Toast(
            symbol: .xmarkSealFill,
            symbolFont: .system(size: 35),
            symbolForegroundStyle: (.white, .red),
            title: "Transaction Failed!",
            message: "Your transaction with iJustine has failed"
        )
    }
}
