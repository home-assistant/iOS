@testable import Shared
import SwiftUI
import Testing

/// What the watch's entity screens report when they are touched, and the geometry behind them.
@MainActor
struct WatchEntityScreenViewsTests {
    private final class Recorder {
        var actions: [WatchEntityAction] = []
        var opensColors = 0
    }

    private let command = WatchEntityCommand(domain: "light", service: "toggle")

    private func view(_ screen: WatchEntityScreen, _ recorder: Recorder) -> WatchEntityScreenView {
        WatchEntityScreenView(
            screen: screen,
            chrome: .drawn,
            onAction: { recorder.actions.append($0) },
            onColors: { recorder.opensColors += 1 }
        )
    }

    @Test func aTapAndAHoldReportWhatTheScreenSaysTheyDo() {
        let recorder = Recorder()
        let screen = WatchEntityScreen(
            content: .fill(.init(value: "Locked")),
            tap: .call(command),
            hold: .alternate
        )
        let view = view(screen, recorder)
        view.tapped()
        view.pressing(true)
        view.pressing(false)
        view.held()
        #expect(recorder.actions == [.call(command), .alternate])
        // A screen that does nothing when touched reports nothing.
        let quiet = self.view(.init(content: .fill(.init(value: "21"))), recorder)
        quiet.tapped()
        quiet.pressing(true)
        quiet.held()
        #expect(recorder.actions.count == 2)
    }

    @Test func onlyAFillWithADraggableLevelIsDragged() {
        let recorder = Recorder()
        let level = WatchEntityLevel(kind: .coverPosition, value: 60, range: 0 ... 100, step: 1, isInverted: true)
        let blind = WatchEntityScreen(content: .fill(.init(value: "60", origin: .top)), level: level)
        #expect(view(blind, recorder).dragOrigin == .top)
        var crownOnly = level
        crownOnly.isDraggable = false
        #expect(view(.init(content: .fill(.init(value: "21")), level: crownOnly), recorder).dragOrigin == nil)
        #expect(view(.init(content: .fill(.init(value: "On"))), recorder).dragOrigin == nil)
        let picture = WatchEntityScreen(content: .picture(.init(color: .black)), level: level)
        #expect(view(picture, recorder).dragOrigin == nil)
    }

    /// What the watch app plays over a screen is only drawn over a camera's picture, and not over
    /// one that cannot be reached.
    @Test func onlyALivePictureIsPlayedOver() {
        let recorder = Recorder()
        let camera = WatchEntityScreen(content: .picture(.init(color: .black, isLive: true)))
        #expect(view(camera, recorder).isLive)
        var unavailable = camera
        unavailable.isUnavailable = true
        #expect(!view(unavailable, recorder).isLive)
        #expect(!view(.init(content: .picture(.init(color: .black))), recorder).isLive)
        #expect(!view(.init(content: .fill(.init(value: "On"))), recorder).isLive)
    }

    /// The reasons stay out of the way until they are asked for, and can be put away again.
    @Test func theCameraErrorStateOpensAndClosesItsDetails() async {
        let details = "HLS stream unavailable"
        let driver = await SwiftUIScreenDriver.show(
            WatchCameraStreamErrorView(details: details, onRetry: {}),
            size: CGSize(width: 208, height: 248),
            inNavigationStack: false
        )
        defer { driver.close() }
        let strings = L10n.Extensions.NotificationContent.ErrorState.self

        let hiddenAtFirst = await !driver.accessibilityLabels().contains(details)
        #expect(hiddenAtFirst)
        let opened = await driver.tapButton(titled: strings.showDetails)
        #expect(opened)
        let shown = await driver.accessibilityLabels().contains(details)
        #expect(shown)
        let closed = await driver.tapButton(titled: strings.hideDetails)
        #expect(closed)
        let hiddenAgain = await !driver.accessibilityLabels().contains(details)
        #expect(hiddenAgain)
    }

    @Test func theCameraErrorStateTriesAgain() async {
        var retries = 0
        let driver = await SwiftUIScreenDriver.show(
            WatchCameraStreamErrorView(details: "") { retries += 1 },
            size: CGSize(width: 208, height: 248),
            inNavigationStack: false
        )
        defer { driver.close() }

        let tapped = await driver.tapButton(titled: L10n.Extensions.NotificationContent.ErrorState.retry)
        #expect(tapped)
        #expect(retries == 1)
        // With nothing to detail there is no row to open.
        let labels = await driver.accessibilityLabels()
        #expect(!labels.contains(L10n.Extensions.NotificationContent.ErrorState.showDetails))
    }

    @Test func everyButtonReportsItsAction() {
        let recorder = Recorder()
        let record: (WatchEntityAction) -> Void = { recorder.actions.append($0) }
        let button = WatchEntityButton(symbol: .system(.plus), title: "More", action: .call(command))
        WatchEntityCornerButton(button: button, onAction: record).act()
        WatchEntityFooterButton(button: button, onAction: record).act()
        WatchEntityBigButtonView(
            model: .init(symbol: .system(.playFill), title: "Run", color: .black, action: .rooms),
            onAction: record
        ).act()
        // A large button with nothing to do reports nothing.
        WatchEntityBigButtonView(
            model: .init(symbol: .system(.playFill), title: "Run", color: .black),
            onAction: record
        )
        .act()
        WatchEntityTileButton(
            tile: .init(id: "home", icon: .shieldHomeIcon, title: "Home", action: .refresh),
            color: .green,
            onAction: record
        ).act()
        WatchEntityMenuRow(item: .init(id: "a", title: "A", action: .alternate), onAction: record).act()
        #expect(recorder.actions == [.call(command), .call(command), .rooms, .refresh, .alternate])
    }

    @Test func aButtonThatAsksFirstOnlyCallsOnceConfirmed() {
        let recorder = Recorder()
        let open = WatchEntityCommand(domain: "lock", service: "open")
        let button = WatchEntityCornerButton(
            button: .init(symbol: .icon(.doorOpenIcon), title: "Open door", action: .confirm(title: "Open?", open)),
            onAction: { recorder.actions.append($0) }
        )
        #expect(button.confirmation?.title == "Open?")
        button.act()
        #expect(recorder.actions.isEmpty)
        button.confirmed()
        #expect(recorder.actions == [.call(open)])
        // A button that doesn't ask has nothing to confirm.
        let plain = WatchEntityCornerButton(
            button: .init(symbol: .system(.plus), title: "More", action: .refresh),
            onAction: { recorder.actions.append($0) }
        )
        plain.confirmed()
        #expect(recorder.actions.count == 1)
    }

    @Test func aKeyAndAPresetReportThemselves() {
        var keys: [WatchEntityCodeEntry.Key] = []
        WatchEntityKeypadKey(key: .digit(7), isEnabled: true, onKey: { keys.append($0) }).act()
        #expect(keys == [.digit(7)])
        var presets: [Int] = []
        let preset = WatchEntityColors.Preset(id: 3, name: "Red", color: .red, command: command)
        WatchEntityColorPresetButton(preset: preset, onPreset: { presets.append($0.id) }).act()
        #expect(presets == [3])
    }

    @Test func aNumberIsDrawnLargerThanAWord() {
        #expect(WatchEntityHeroView.isNumber("43"))
        #expect(WatchEntityHeroView.isNumber("21.5"))
        #expect(WatchEntityHeroView.isNumber("52:34"))
        #expect(!WatchEntityHeroView.isNumber("2027.1.0"))
        #expect(!WatchEntityHeroView.isNumber("1:05:00"))
        #expect(!WatchEntityHeroView.isNumber("7:30 AM"))
        #expect(!WatchEntityHeroView.isNumber("Open"))
        #expect(!WatchEntityHeroView.isNumber(""))
    }

    @Test func aScreenIsNeverScaledToNothing() {
        // A screen is laid out once before it has a size.
        #expect(WatchEntityScreenView.scale(forWidth: 0) == 0.5)
        #expect(WatchEntityScreenView.scale(forWidth: 208) == 1)
        #expect(WatchEntityScreenView.scale(forWidth: 162) < 1)
        #expect(WatchEntityScreenView.scale(forWidth: 1000) == 1.4)
    }

    @Test func whatTheScreenSaysStaysUnderTheName() {
        // In the middle, and a little higher when something is under it.
        #expect(WatchEntityFillView.heroTop(height: 100, in: 248, lift: 0, scale: 1) == 74)
        #expect(WatchEntityFillView.heroTop(height: 100, in: 248, lift: 6, scale: 1) == 68)
        // Too tall for that: it starts under the name instead of behind it.
        #expect(WatchEntityFillView.heroTop(height: 160, in: 248, lift: 6, scale: 1) == 50)
        // On a smaller watch the name is as much smaller as everything else.
        #expect(WatchEntityFillView.heroTop(height: 140, in: 198, lift: 6, scale: 0.8) == 40)
    }

    // MARK: - Geometry

    @Test func theColorCoversTheScreenFromWhereItComes() {
        let rect = CGRect(x: 0, y: 0, width: 200, height: 100)
        #expect(WatchEntityFillShape(origin: .bottom, level: 0.25).path(in: rect).boundingRect == CGRect(
            x: 0,
            y: 75,
            width: 200,
            height: 25
        ))
        #expect(WatchEntityFillShape(origin: .top, level: 0.25).path(in: rect).boundingRect == CGRect(
            x: 0,
            y: 0,
            width: 200,
            height: 25
        ))
        // Panels never leave the screen entirely.
        #expect(WatchEntityFillShape(origin: .side, level: 0).path(in: rect).boundingRect.width == 20)
        let curtains = WatchEntityFillShape(origin: .sides, level: 1).path(in: rect)
        #expect(curtains.boundingRect == rect)
        #expect(!WatchEntityFillShape(origin: .sides, level: 0).path(in: rect).contains(CGPoint(x: 100, y: 50)))
        var shape = WatchEntityFillShape(origin: .bottom, level: 0.2)
        shape.animatableData = 0.6
        #expect(shape.animatableData == 0.6)
    }

    @Test func aTouchAsksForTheLevelThatReachesIt() {
        let size = CGSize(width: 200, height: 100)
        #expect(WatchEntityFillShape.level(at: CGPoint(x: 10, y: 25), in: size, origin: .bottom) == 0.75)
        #expect(WatchEntityFillShape.level(at: CGPoint(x: 10, y: 25), in: size, origin: .top) == 0.25)
        #expect(WatchEntityFillShape.level(at: CGPoint(x: 100, y: 25), in: size, origin: .sides) == 1)
        #expect(WatchEntityFillShape.level(at: CGPoint(x: 0, y: 25), in: size, origin: .sides) == 0)
        // A touch on the edge of a panel asks for the level the panel is at.
        let rect = CGRect(origin: .zero, size: size)
        let side = WatchEntityFillShape(origin: .side, level: 0.5).path(in: rect).boundingRect.maxX
        #expect(abs(WatchEntityFillShape.level(at: CGPoint(x: side, y: 25), in: size, origin: .side) - 0.5) < 0.0001)
        // Half closed curtains each cover 55 of the 100 points of their side.
        let edge = CGPoint(x: 55, y: 25)
        #expect(abs(WatchEntityFillShape.level(at: edge, in: size, origin: .sides) - 0.5) < 0.0001)
        // The part of a panel that never leaves the screen asks for nothing.
        #expect(WatchEntityFillShape.level(at: CGPoint(x: 10, y: 25), in: size, origin: .side) == 0)
        #expect(WatchEntityFillShape.level(at: CGPoint(x: 10, y: 500), in: size, origin: .top) == 1)
        #expect(WatchEntityFillShape.level(at: .zero, in: .zero, origin: .top) == 0)
    }

    @Test func aPointOfTheWheelIsAHueAndASaturation() {
        let size = CGSize(width: 100, height: 100)
        let right = WatchEntityColorWheel.color(at: CGPoint(x: 100, y: 50), in: size)
        #expect(right.hue == 0)
        #expect(right.saturation == 1)
        let top = WatchEntityColorWheel.color(at: CGPoint(x: 50, y: 0), in: size)
        #expect(abs(top.hue - 0.75) < 0.0001)
        #expect(WatchEntityColorWheel.color(at: CGPoint(x: 50, y: 50), in: size).saturation == 0)
        #expect(WatchEntityColorWheel.color(at: CGPoint(x: 500, y: 50), in: size).saturation == 1)
        #expect(WatchEntityColorWheel.color(at: .zero, in: .zero).saturation == 0)
        let point = WatchEntityColorWheel.point(hue: 0.25, saturation: 0.5, in: size)
        #expect(abs(point.x - 50) < 0.0001)
        #expect(abs(point.y - 75) < 0.0001)
        // On the screen the wheel is centred and a little smaller than the screen.
        let screen = CGSize(width: 200, height: 250)
        #expect(WatchEntityColorWheelView.wheelSize(in: screen) == CGSize(width: 172, height: 172))
        #expect(WatchEntityColorWheelView.color(at: CGPoint(x: 100, y: 125), in: screen).saturation == 0)
    }

    @Test func aTouchOnTheTemperatureIsRoundedToFiftyKelvin() {
        let range = 2000.0 ... 6500.0
        #expect(WatchEntityColorTemperatureView.kelvin(atX: 16, width: 232, range: range) == 2000)
        #expect(WatchEntityColorTemperatureView.kelvin(atX: 400, width: 232, range: range) == 6500)
        #expect(WatchEntityColorTemperatureView.kelvin(atX: 116, width: 232, range: range) == 4250)
        #expect(WatchEntityColorTemperatureView.kelvin(atX: 10, width: 20, range: range) == 2000)
    }

    @Test func aLineIsDrawnThroughADayOfValues() {
        let size = CGSize(width: 100, height: 50)
        let points = WatchEntitySparkline.points(for: [1, 3, 2], in: size)
        #expect(points.map(\.x) == [0, 50, 100])
        #expect(points[1].y < points[2].y)
        #expect(points[2].y < points[0].y)
        // A flat day is a flat line, and one value is no line.
        #expect(Set(WatchEntitySparkline.points(for: [2, 2], in: size).map(\.y)).count == 1)
        #expect(WatchEntitySparkline.points(for: [1], in: size).isEmpty)
        #expect(WatchEntitySparkline.line([]).isEmpty)
        #expect(WatchEntitySparkline.area([], height: 50).isEmpty)
        #expect(WatchEntitySparkline.area(points, height: 50).boundingRect.maxY == 50)
    }
}
