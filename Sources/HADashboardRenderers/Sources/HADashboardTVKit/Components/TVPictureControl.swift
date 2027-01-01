#if os(tvOS)
import SwiftUI

/// Something small on a picture that the remote can stop on: an entity's icon, its state, a button.
///
/// It has no room for its name, which is said over it in a bubble while it has focus. As on a tile,
/// selecting it acts and holding Select opens the details.
struct TVPictureControl<Label: View>: View {
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    @FocusState private var isFocused: Bool

    /// What the bubble says. `nil` for something that says all there is by itself.
    let caption: String?
    /// What it is, for VoiceOver.
    let accessibilityLabel: String
    /// What holding Select does, and what to call it.
    var hold: (name: String, action: () -> Void)?
    let action: () -> Void
    @ViewBuilder let label: (_ isFocused: Bool) -> Label

    var body: some View {
        label(isFocused)
            .scaleEffect(isFocused && !reduceMotion ? 1.14 : 1)
            .shadow(color: .black.opacity(isFocused ? 0.6 : 0), radius: 18, y: 10)
            .overlay(alignment: .top) {
                if isFocused, let caption {
                    bubble(caption)
                }
            }
            .focusable()
            .focused($isFocused)
            .onTapGesture(perform: action)
            .onLongPressGesture(minimumDuration: 0.5) {
                (hold?.action ?? action)()
            }
            .animation(reduceMotion ? nil : .easeOut(duration: 0.18), value: isFocused)
            .accessibilityElement(children: .ignore)
            .accessibilityLabel(accessibilityLabel)
            .accessibilityAddTraits(.isButton)
            .accessibilityAction(.default, action)
            .accessibilityActions {
                if let hold {
                    Button(hold.name, action: hold.action)
                }
            }
            // The bubble goes over whatever is next to it.
            .zIndex(isFocused ? 1 : 0)
    }

    private func bubble(_ text: String) -> some View {
        Text(text)
            .font(.system(size: 24, weight: .semibold))
            .foregroundStyle(.black)
            .lineLimit(1)
            .padding(.horizontal, 20)
            .padding(.vertical, 10)
            .background(.white, in: RoundedRectangle(cornerRadius: 16, style: .continuous))
            .shadow(color: .black.opacity(0.35), radius: 12, y: 6)
            .fixedSize()
            // Of no height, and so standing on the top edge of what it is about.
            .frame(width: 0, height: 0, alignment: .bottom)
            .offset(y: -18)
            .allowsHitTesting(false)
    }
}

#Preview {
    TVPictureControl(caption: "Porch light · On", accessibilityLabel: "Porch light, On", action: {}) { isFocused in
        TVPictureIcon(icon: .lightbulbIcon, color: .yellow, isFocused: isFocused)
    }
    .padding(120)
}
#endif
