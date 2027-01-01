import SwiftUI

/// One entity's screen on the watch, drawn from what `WatchEntityScreenBuilder` decided.
///
/// It draws and reports what was touched; the watch app's host owns the state, the crown, a drag
/// over the screen and the calls to the server.
public struct WatchEntityScreenView: View {
    let screen: WatchEntityScreen
    let chrome: WatchEntityChrome
    let image: UIImage?
    let live: AnyView?
    let onAction: (WatchEntityAction) -> Void
    let onColors: () -> Void
    @State private var holdProgress: Double = 0

    /// How much larger or smaller than on a 46 mm watch, which the sizes are given for, things are
    /// drawn on a screen of the given width. Never nothing: a screen is laid out once before it has a
    /// size, and an icon can't be drawn at no size at all.
    public static func scale(forWidth width: CGFloat) -> CGFloat {
        min(max(width / 208, 0.5), 1.4)
    }

    /// How long the screen is held before it acts.
    public static let holdDuration: TimeInterval = 0.8

    /// - Parameter live: what the watch app plays over a picture that is live (a camera's stream),
    ///   under the buttons the screen draws itself. The players are the app's, so it brings them.
    public init(
        screen: WatchEntityScreen,
        chrome: WatchEntityChrome,
        image: UIImage? = nil,
        live: AnyView? = nil,
        onAction: @escaping (WatchEntityAction) -> Void,
        onColors: @escaping () -> Void
    ) {
        self.screen = screen
        self.chrome = chrome
        self.image = image
        self.live = live
        self.onAction = onAction
        self.onColors = onColors
    }

    /// Where the colour of the screen comes from, for a drag that moves it. Nil when the screen isn't
    /// one a drag moves.
    public var dragOrigin: WatchEntityFill.Origin? {
        guard screen.level?.isDraggable == true, case let .fill(fill) = screen.content else { return nil }
        return fill.origin
    }

    /// Whether the screen is a picture the watch plays live over.
    public var isLive: Bool {
        guard case let .picture(picture) = screen.content else { return false }
        return picture.isLive && !screen.isUnavailable
    }

    func tapped() {
        if let tap = screen.tap {
            onAction(tap)
        }
    }

    func held() {
        holdProgress = 0
        if let hold = screen.hold {
            onAction(hold)
        }
    }

    /// While the screen is held, the colour it is going to rises over it.
    func pressing(_ isPressing: Bool) {
        guard screen.hold != nil else { return }
        withAnimation(isPressing ? .linear(duration: Self.holdDuration) : .easeOut(duration: 0.2)) {
            holdProgress = isPressing ? 1 : 0
        }
    }

    public var body: some View {
        content
            .overlay {
                if isLive {
                    live
                }
            }
            .opacity(screen.isUnavailable ? 0.6 : 1)
            .overlay {
                if chrome == .drawn {
                    WatchEntityCornerButtons(screen: screen, onAction: onAction)
                }
            }
            .background(.black)
    }

    @ViewBuilder
    private var content: some View {
        switch screen.content {
        case let .fill(fill):
            WatchEntityFillView(
                fill: fill,
                hasBottomButtons: screen.hasBottomButtons,
                holdProgress: holdProgress,
                onAction: onAction,
                onColors: onColors
            )
            .contentShape(Rectangle())
            .onTapGesture(perform: tapped)
            .onLongPressGesture(minimumDuration: Self.holdDuration, perform: held, onPressingChanged: pressing)
        case let .button(model):
            WatchEntityBigButtonView(model: model, onAction: onAction)
        case let .chart(chart):
            WatchEntityChartView(chart: chart)
        case let .picture(picture):
            WatchEntityPictureView(picture: picture, image: image)
        case let .weather(weather):
            WatchEntityWeatherView(weather: weather)
        case let .tiles(tiles):
            WatchEntityTilesView(model: tiles, onAction: onAction)
        case let .menu(menu):
            WatchEntityMenuView(menu: menu, onAction: onAction)
        }
    }
}

#Preview {
    WatchEntityScreenView(
        screen: .init(
            content: .fill(.init(icon: .fanIcon, value: "50", unit: "%", level: 0.5, color: .cyan)),
            trailing: .init(symbol: .system(.arrowLeftAndRight), title: "Oscillate", action: .refresh)
        ),
        chrome: .drawn,
        onAction: { _ in },
        onColors: {}
    )
    .frame(width: 208, height: 248)
}
