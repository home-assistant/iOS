@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// Draws the watch's screen for every kind of entity, at the size of a 46 mm watch, with the corner
/// buttons the screen draws itself where the system has no bars for them.
@MainActor
@Suite(.sharedState)
struct WatchEntityScreenSnapshotTests {
    init() {
        MaterialDesignIcons.register()
    }

    @Test func lights() {
        assertScreens(WatchEntitySample.lights)
    }

    @Test func toggles() {
        assertScreens(WatchEntitySample.toggles)
    }

    @Test func covers() {
        assertScreens(WatchEntitySample.covers)
    }

    @Test func locks() {
        assertScreens(WatchEntitySample.locks)
    }

    @Test func climates() {
        assertScreens(WatchEntitySample.climates)
    }

    @Test func machines() {
        assertScreens(WatchEntitySample.machines)
    }

    @Test func mediaPlayers() {
        assertScreens(WatchEntitySample.media)
    }

    @Test func alarms() {
        assertScreens(WatchEntitySample.alarms)
    }

    @Test func sensors() {
        assertScreens(WatchEntitySample.sensors)
    }

    @Test func binarySensors() {
        assertScreens(WatchEntitySample.binarySensors)
    }

    @Test func helpers() {
        assertScreens(WatchEntitySample.helpers)
    }

    @Test func others() {
        assertScreens(WatchEntitySample.others)
    }

    @Test func pictureOnceRead() {
        let image = UIGraphicsImageRenderer(size: CGSize(width: 40, height: 40)).image { context in
            UIColor.systemTeal.setFill()
            context.fill(CGRect(x: 0, y: 0, width: 40, height: 40))
            UIColor.systemYellow.setFill()
            context.fill(CGRect(x: 0, y: 20, width: 40, height: 20))
        }
        assertWatch(
            WatchEntityScreenView(
                screen: WatchEntitySample.named("camera").screen,
                chrome: .drawn,
                image: image,
                onAction: { _ in },
                onColors: {}
            ),
            named: "camera-read"
        )
    }

    /// What a camera's screen shows when no method could play it, with the reasons closed and open.
    @Test func cameraThatCannotPlay() {
        let details = [
            L10n.Extensions.NotificationContent.Error.Request.hlsUnavailable,
            L10n.CameraPlayer.Errors.noStreamAvailable,
        ].joined(separator: "\n\n")
        assertWatch(
            WatchCameraStreamErrorView(details: details, onRetry: {}),
            named: "camera-error",
            drawHierarchyInKeyWindow: true
        )
        assertWatch(
            WatchCameraStreamErrorView(details: details, showsDetails: true, onRetry: {}),
            named: "camera-error-details",
            drawHierarchyInKeyWindow: true
        )
        assertWatch(
            WatchCameraStreamErrorView(details: "", onRetry: {}),
            named: "camera-error-no-details",
            drawHierarchyInKeyWindow: true
        )
    }

    /// What the watch app plays over a camera's picture goes under the buttons the screen draws.
    @Test func cameraPlayedOver() {
        assertWatch(
            WatchEntityScreenView(
                screen: WatchEntitySample.named("camera").screen,
                chrome: .drawn,
                live: AnyView(LinearGradient(colors: [.teal, .indigo], startPoint: .top, endPoint: .bottom)),
                onAction: { _ in },
                onColors: {}
            ),
            named: "camera-live"
        )
    }

    @Test func holdingALockedLock() {
        guard case let .fill(fill) = WatchEntitySample.named("lock-locked").screen.content else {
            Issue.record("A lock is a fill")
            return
        }
        assertWatch(
            WatchEntityFillView(
                fill: fill,
                hasBottomButtons: false,
                holdProgress: 0.5,
                onAction: { _ in },
                onColors: {}
            ),
            named: "lock-held"
        )
    }

    @Test func colorPages() throws {
        let colors = try #require(WatchEntitySample.named("light").screen.colors)
        assertWatch(
            WatchEntityColorPresetsView(colors: colors, onPreset: { _ in }, onWheel: {}, onTemperature: {}),
            named: "color-presets"
        )
        assertWatch(
            WatchEntityColorWheelView(hue: colors.hue ?? 0, saturation: colors.saturation ?? 0),
            named: "color-wheel"
        )
        assertWatch(
            WatchEntityColorTemperatureView(range: 2000 ... 6500, kelvin: 3200),
            named: "color-temperature"
        )
    }

    @Test func pages() throws {
        let more = try #require(WatchEntitySample.named("climate-heat").screen.top)
        guard case let .menu(menu) = more.action else {
            Issue.record("The top button of a thermostat opens a list")
            return
        }
        assertWatch(WatchEntityMenuView(menu: menu, onAction: { _ in }), named: "menu", drawHierarchyInKeyWindow: true)
        var entry = WatchEntityCodeEntry()
        _ = entry.press(.digit(1))
        _ = entry.press(.digit(2))
        assertWatch(WatchEntityKeypadView(entry: entry, onKey: { _ in }), named: "keypad")
    }

    private func assertScreens(
        _ samples: [WatchEntitySample],
        file: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line
    ) {
        for sample in samples {
            assertWatch(
                WatchEntityScreenView(screen: sample.screen, chrome: .drawn, onAction: { _ in }, onColors: {}),
                named: sample.name,
                // Lists only draw their rows in a window.
                drawHierarchyInKeyWindow: sample.name == "select",
                file: file,
                testName: testName,
                line: line
            )
        }
    }

    private func assertWatch(
        _ view: some View,
        named name: String,
        drawHierarchyInKeyWindow: Bool = false,
        file: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line
    ) {
        assertSnapshot(
            of: view.environment(\.colorScheme, .dark).background(Color.black),
            drawHierarchyInKeyWindow: drawHierarchyInKeyWindow,
            layout: .fixed(width: 208, height: 248),
            // The scale of the watch, whatever the simulator the tests run on.
            traits: UITraitCollection(traitsFrom: [.init(userInterfaceStyle: .dark), .init(displayScale: 2)]),
            named: name,
            file: file,
            testName: "watchEntity",
            line: line
        )
    }
}
