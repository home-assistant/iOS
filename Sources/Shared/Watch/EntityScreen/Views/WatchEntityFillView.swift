import SwiftUI

/// The screen that is its colour: the colour covers it up to the level, from edge to edge, and what
/// it says is drawn over it, dark where the colour is behind it.
struct WatchEntityFillView: View {
    let fill: WatchEntityFill
    /// Whether the bottom corners hold buttons, which moves the text up a little.
    let hasBottomButtons: Bool
    /// 0...1 while the screen is held: how far the hold's colour has risen.
    let holdProgress: Double
    let onAction: (WatchEntityAction) -> Void
    /// Called when the light's colour button is pressed.
    let onColors: () -> Void

    var body: some View {
        GeometryReader { proxy in
            let size = proxy.size
            let scale = WatchEntityScreenView.scale(forWidth: size.width)
            let shape = WatchEntityFillShape(origin: fill.origin, level: fill.level)
            let ink: Color = fill.usesDarkText ? .black : .white
            ZStack {
                fill.base
                shape.fill(fill.color)
                decoration(size: size).mask(shape)
                if case let .steps(count) = fill.decoration, count > 1 {
                    steps(count)
                }
                if let holdColor = fill.holdColor, holdProgress > 0 {
                    // The colour the screen is going to, rising while it is held.
                    WatchEntityFillShape(origin: .bottom, level: holdProgress).fill(holdColor)
                }
                hero(size: size, scale: scale).foregroundStyle(fill.base == .black ? Color.white : ink)
                hero(size: size, scale: scale).foregroundStyle(ink).mask(shape)
                WatchEntityTopFade(scale: scale)
                bottom
                    .frame(width: size.width, height: size.height, alignment: .bottom)
            }
        }
        .ignoresSafeArea()
    }

    /// The text sits a little above the middle when something is under it.
    private var lift: CGFloat {
        if fill.footer != nil {
            return 20
        }
        return fill.timeline != nil ? 14 : (hasBottomButtons ? 6 : 0)
    }

    /// Where the top of what the screen says goes, given how tall it is: in the middle, and never
    /// under the entity's name, which the watch shows below the clock.
    static func heroTop(height: CGFloat, in screenHeight: CGFloat, lift: CGFloat, scale: CGFloat) -> CGFloat {
        max(50 * scale, screenHeight / 2 - lift * scale - height / 2)
    }

    private func hero(size: CGSize, scale: CGFloat) -> some View {
        WatchEntityHeroView(fill: fill, scale: scale)
            .alignmentGuide(.top) { hero in
                -Self.heroTop(height: hero.height, in: size.height, lift: lift, scale: scale)
            }
            .frame(width: size.width, height: size.height, alignment: .top)
    }

    @ViewBuilder
    private func decoration(size: CGSize) -> some View {
        switch fill.decoration {
        case let .slats(gap):
            // The slats of a blind, and the rail at its lower edge.
            VStack(spacing: gap - 2) {
                ForEach(0 ..< max(Int(size.height / gap), 1), id: \.self) { _ in
                    Rectangle().fill(.black.opacity(0.2)).frame(height: 2)
                }
            }
            .frame(height: size.height, alignment: .top)
            .clipped()
            .overlay(alignment: .top) {
                Rectangle().fill(.black.opacity(0.35)).frame(height: 5).offset(y: size.height * fill.level - 5)
            }
        default:
            if fill.origin == .sides || fill.origin == .side {
                // Folds, so the panels read as fabric.
                HStack(spacing: 14) {
                    ForEach(0 ..< max(Int(size.width / 16), 1), id: \.self) { _ in
                        Rectangle().fill(.black.opacity(0.16)).frame(width: 2)
                    }
                }
                .frame(width: size.width)
            }
        }
    }

    private func steps(_ count: Int) -> some View {
        VStack(spacing: 0) {
            ForEach(1 ..< count, id: \.self) { _ in
                Spacer()
                Rectangle().fill(.black.opacity(0.55)).frame(height: 3)
            }
            Spacer()
        }
        .allowsHitTesting(false)
    }

    @ViewBuilder
    private var bottom: some View {
        if let footer = fill.footer {
            WatchEntityFooterButton(button: footer, onAction: onAction)
                .padding(.horizontal, 14)
                .padding(.bottom, 12)
        } else if let timeline = fill.timeline {
            WatchEntityTimelineView(periods: timeline, color: fill.color, isOnColor: fill.level >= 1)
                .padding(.horizontal, 26)
                .padding(.bottom, 22)
        } else if let swatch = fill.swatch {
            Button(action: onColors) {
                WatchEntityColorSwatch(color: swatch)
            }
            .buttonStyle(.plain)
            .accessibilityLabel(Text(verbatim: L10n.Component.Light.color))
            .padding(.trailing, 15)
            .padding(.bottom, 17)
            .frame(maxWidth: .infinity, alignment: .trailing)
        }
    }
}

#Preview {
    WatchEntityFillView(
        fill: .init(icon: .lightbulbIcon, value: "43", unit: "%", level: 0.43, color: .orange, swatch: .orange),
        hasBottomButtons: false,
        holdProgress: 0,
        onAction: { _ in },
        onColors: {}
    )
    .frame(width: 208, height: 248)
}
