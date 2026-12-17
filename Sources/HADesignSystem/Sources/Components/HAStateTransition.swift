#if !os(watchOS)
import SwiftUI

/// How what stands for a state moves to what stands for the next one: the timing of it, and how a
/// glyph gives way to another.
public enum HAStateTransition {
    /// How far a glyph shrinks on its way out, and grows from on its way in.
    static let glyphScale = 0.5

    /// The animation of a change of state. Someone who asked the system for less motion gets a
    /// short fade with nothing moving.
    public static func animation(reducesMotion: Bool) -> Animation {
        reducesMotion ? .easeInOut(duration: 0.15) : .spring(response: 0.32, dampingFraction: 0.78)
    }

    /// One glyph leaving while the next arrives: both fade, and unless less motion was asked for,
    /// the one shrinks away as the other grows into its place.
    public static func glyph(reducesMotion: Bool) -> AnyTransition {
        reducesMotion ? .opacity : .opacity.combined(with: .scale(scale: glyphScale))
    }
}
#endif
