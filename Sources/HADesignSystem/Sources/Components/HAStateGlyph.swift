#if !os(watchOS)
import HAIconic
import SwiftUI

/// A glyph that stands for a state: a bulb that is on or off, a lock that is open or shut.
///
/// When the state changes it, the glyph it was gives way to the one it becomes, and its colour
/// turns to the new one, rather than both being swapped under the eye. The glyph animates on its
/// own, whatever redraws it, so that every place a state is drawn moves the same way.
///
/// No frontend counterpart: `ha-state-icon` swaps its glyph at once, and only `ha-tile-icon`
/// eases its colours (180 ms). This is how a native control changes its symbol.
public struct HAStateGlyph: View {
    @Environment(\.accessibilityReduceMotion) private var reducesMotion

    private let icon: MaterialDesignIcons
    private let size: CGFloat
    private let color: Color

    public init(icon: MaterialDesignIcons, size: CGFloat, color: Color) {
        self.icon = icon
        self.size = size
        self.color = color
    }

    public var body: some View {
        // The stack is what stays while the glyphs inside it come and go.
        ZStack {
            MaterialDesignIconsImage(icon: icon, size: size)
                .id(icon.name)
                .transition(HAStateTransition.glyph(reducesMotion: reducesMotion))
        }
        .foregroundStyle(color)
        .animation(HAStateTransition.animation(reducesMotion: reducesMotion), value: icon.name)
        .animation(HAStateTransition.animation(reducesMotion: reducesMotion), value: color)
    }
}

#Preview {
    HAStateGlyphPreview()
}

/// Taps swap the glyph and its colour, to see one give way to the other.
private struct HAStateGlyphPreview: View {
    @State private var isOn = false

    var body: some View {
        Button {
            isOn.toggle()
        } label: {
            HAStateGlyph(
                icon: isOn ? .lightbulbOnIcon : .lightbulbOffIcon,
                size: 48,
                color: isOn ? .haWarningColor : .haDisabled
            )
        }
        .buttonStyle(.plain)
        .padding()
    }
}

#endif
