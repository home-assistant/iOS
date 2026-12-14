@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Renders the Dynamic Island toast and drives the overlay that hosts it in its own window. The
/// overlay follows `ToastPresenter.shared`, a process-wide singleton, so the suite serializes with
/// other shared-state tests and always hides what it showed.
@MainActor
@Suite(.sharedState)
struct ToastOverlayTests {
    private var appScene: UIWindowScene? {
        UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
    }

    private func host(_ view: some View, inScene: Bool) -> UIWindow {
        let window: UIWindow
        if inScene, let appScene {
            window = UIWindow(windowScene: appScene)
        } else {
            window = UIWindow(frame: CGRect(x: 0, y: 0, width: 390, height: 844))
        }
        window.frame = CGRect(x: 0, y: 0, width: 390, height: 844)
        window.rootViewController = UIHostingController(rootView: view)
        window.isHidden = false
        settle(window)
        return window
    }

    private func settle(_ window: UIWindow, turns: Int = 3) {
        for _ in 0 ..< turns {
            window.layoutIfNeeded()
            RunLoop.main.run(until: Date().addingTimeInterval(0.02))
        }
    }

    private func tearDown(_ window: UIWindow) {
        window.isHidden = true
        window.rootViewController = nil
    }

    /// Rows of one pixel column, well clear of the icon and text, split into the rows the toast covers
    /// and the ones among them the rim lights up. The toast is black, so it is told apart from what is
    /// behind it by rendering over red.
    @available(iOS 18, *)
    private func toastColumn(isExpanded: Bool, colorScheme: ColorScheme) throws -> (toast: [Int], rim: [Int]) {
        let toast = Toast(symbol: .wifi, symbolForegroundStyle: (.white, .blue), title: "A", message: "")
        let window = host(
            ZStack {
                Color(red: 1, green: 0, blue: 0).ignoresSafeArea()
                ToastView(toast: toast, isExpanded: isExpanded)
            }
            .environment(\.colorScheme, colorScheme),
            inScene: true
        )
        defer { tearDown(window) }

        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        let image = UIGraphicsImageRenderer(size: window.bounds.size, format: format).image { _ in
            window.drawHierarchy(in: window.bounds, afterScreenUpdates: true)
        }
        let cgImage = try #require(image.cgImage)
        let context = try #require(CGContext(
            data: nil,
            width: cgImage.width,
            height: cgImage.height,
            bitsPerComponent: 8,
            bytesPerRow: cgImage.width * 4,
            space: CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        ))
        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: cgImage.width, height: cgImage.height))
        let pixels = try #require(context.data).assumingMemoryBound(to: UInt8.self)

        let column = cgImage.width * 3 / 4
        var toastRows: [Int] = []
        var rimRows: [Int] = []
        for row in 0 ..< cgImage.height {
            let offset = (row * cgImage.width + column) * 4
            let red = pixels[offset]
            let green = pixels[offset + 1]
            if red > 200, green < 60 { continue }
            toastRows.append(row)
            if green > 20 { rimRows.append(row) }
        }
        return (toastRows, rimRows)
    }

    @available(iOS 18, *)
    @Test func toastViewRendersExpandedCollapsedAndEmpty() {
        for inScene in [false, true] {
            for (toast, expanded) in [(Toast.example1, true), (Toast.example2, false), (nil, false)] {
                for direction in [LayoutDirection.leftToRight, .rightToLeft] {
                    let window = host(
                        ToastView(toast: toast, isExpanded: expanded).environment(\.layoutDirection, direction),
                        inScene: inScene
                    )
                    tearDown(window)
                }
            }
        }
        #expect(Toast.example1.title != Toast.example2.title)
        #expect(Toast.example1.symbol != Toast.example2.symbol)
    }

    @available(iOS 18, *)
    @Test(arguments: [ColorScheme.light, .dark])
    func expandedToastDrawsItsRimOnTheBottomEdgeOnly(colorScheme: ColorScheme) throws {
        let column = try toastColumn(isExpanded: true, colorScheme: colorScheme)
        let top = try #require(column.toast.first)
        let bottom = try #require(column.toast.last)
        let firstRimRow = try #require(column.rim.first)

        #expect(bottom - top > 40)
        #expect(firstRimRow >= bottom - 2)
    }

    @available(iOS 18, *)
    @Test(arguments: [ColorScheme.light, .dark])
    func collapsedToastDrawsNoRim(colorScheme: ColorScheme) throws {
        let column = try toastColumn(isExpanded: false, colorScheme: colorScheme)
        #expect(column.rim.isEmpty)
    }

    @available(iOS 18, *)
    @Test func overlayInstallsItsWindowAndFollowsThePresenter() {
        let presenter = ToastPresenter.shared
        presenter.hideCurrent()
        defer { presenter.hideCurrent() }

        let window = host(Color.clear.toastOverlay(), inScene: true)
        defer { tearDown(window) }

        presenter.show(
            id: "overlay-test",
            symbol: .applewatch,
            symbolForegroundStyle: (.white, .blue),
            title: "Title",
            message: "Message"
        )
        settle(window)
        #expect(presenter.toast?.title == "Title")

        presenter.hide(id: "another-toast")
        #expect(presenter.toast != nil)
        presenter.hide(id: "overlay-test")
        settle(window)
        #expect(presenter.toast == nil)

        // Showing again before the hide delay elapses cancels the pending hide.
        presenter.show(toast: .example1)
        settle(window)
        presenter.hideCurrent()
        settle(window)
        #expect(presenter.toast == nil)
    }

    /// The overlay's window lets every touch through, except those on a toast that has an action.
    @available(iOS 18, *)
    @Test func onlyAToastWithAnActionTakesTouchesAndOnlyOnItself() {
        let presenter = ToastPresenter.shared
        presenter.hideCurrent()
        defer { presenter.hideCurrent() }
        presenter.toastFrame = CGRect(x: 10, y: 10, width: 380, height: 90)
        let onToast = CGPoint(x: 200, y: 50)
        let offToast = CGPoint(x: 200, y: 400)

        presenter.show(toast: Toast(symbol: .wifi, symbolForegroundStyle: (.white, .blue), title: "A", message: ""))
        #expect(!presenter.acceptsTouch(at: onToast))

        var tapped = 0
        presenter.show(toast: Toast(
            symbol: .wifi,
            symbolForegroundStyle: (.white, .blue),
            title: "A",
            message: "",
            action: { tapped += 1 }
        ))
        #expect(presenter.acceptsTouch(at: onToast))
        #expect(!presenter.acceptsTouch(at: offToast))

        presenter.performAction()
        #expect(tapped == 1)
        #expect(presenter.toast == nil)
        #expect(!presenter.acceptsTouch(at: onToast))
        // With nothing shown, a tap does nothing.
        presenter.performAction()
        #expect(tapped == 1)
    }

    /// A toast with an action and its link title grows to fit a second line of message and the link;
    /// an action alone, without a title to show, keeps the plain layout.
    @available(iOS 18, *)
    @Test func aToastWithAnActionLinkIsTaller() throws {
        let message = "A message long enough to need a second line once the toast has room for one."

        /// The height `ToastView` reports for `toast`, polled for: the first layout pass can take a while
        /// on a busy machine.
        func height(of toast: Toast) -> CGFloat? {
            var frame: CGRect?
            let window = host(
                ToastView(toast: toast, isExpanded: true, onFrameChange: { frame = $0 }),
                inScene: true
            )
            defer { tearDown(window) }
            let deadline = Date().addingTimeInterval(30)
            while frame == nil, Date() < deadline {
                settle(window)
            }
            return frame?.height
        }

        let plain = Toast(symbol: .wifi, symbolForegroundStyle: (.white, .blue), title: "A", message: message)
        var actionOnly = plain
        actionOnly.action = {}
        var withLink = actionOnly
        withLink.actionTitle = "Learn more"

        #expect(!plain.hasActionLink)
        #expect(!actionOnly.hasActionLink)
        #expect(withLink.hasActionLink)
        let plainHeight = try #require(height(of: plain))
        let actionOnlyHeight = try #require(height(of: actionOnly))
        let withLinkHeight = try #require(height(of: withLink))
        #expect(actionOnlyHeight == plainHeight)
        #expect(withLinkHeight == plainHeight + 40)
    }

    /// VoiceOver, and the end-to-end tests, see the toast as one element carrying all of its text.
    @available(iOS 18, *)
    @Test func theToastIsOneAccessibilityElement() async {
        let toast = Toast(
            id: "alert",
            symbol: .exclamationmarkTriangleFill,
            symbolForegroundStyle: (.white, .orange),
            title: "Security alert",
            message: "Update now",
            action: {},
            actionTitle: "Learn more"
        )
        let driver = await SwiftUIScreenDriver.show(ToastView(toast: toast, isExpanded: true), inNavigationStack: false)
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(
            labels
                .contains { $0.contains("Security alert") && $0.contains("Update now") && $0.contains("Learn more") }
        )
    }

    /// A persistent toast stays until the user deals with it, whatever duration it is shown with, and takes
    /// touches around itself even without an action, so it can be swiped away.
    @available(iOS 18, *)
    @Test func aPersistentToastStaysAndTakesTouchesAroundItself() async throws {
        let presenter = ToastPresenter.shared
        presenter.hideCurrent()
        defer { presenter.hideCurrent() }
        presenter.toastFrame = CGRect(x: 10, y: 10, width: 380, height: 90)
        let persistent = Toast(
            id: "persistent",
            symbol: .wifi,
            symbolForegroundStyle: (.white, .blue),
            title: "A",
            message: "",
            style: .persistent
        )

        presenter.show(toast: persistent, duration: 0.05)
        try await Task.sleep(for: .milliseconds(300))
        #expect(presenter.toast?.style == .persistent)
        // Its close button straddles the corner, just outside the frame.
        #expect(presenter.acceptsTouch(at: CGPoint(x: 5, y: 5)))
        #expect(!presenter.acceptsTouch(at: CGPoint(x: 200, y: 400)))

        presenter.hideCurrent()
        #expect(presenter.toast == nil)
    }

    /// A standard toast shown over a persistent one covers it only until it goes.
    @available(iOS 18, *)
    @Test func aStandardToastOnlyCoversAPersistentOne() {
        let presenter = ToastPresenter.shared
        presenter.hideCurrent()
        defer { presenter.hideCurrent() }
        let persistent = Toast(
            id: "persistent",
            symbol: .wifi,
            symbolForegroundStyle: (.white, .blue),
            title: "Alert",
            message: "",
            style: .persistent
        )

        presenter.show(toast: persistent)
        presenter.show(toast: Toast(
            id: "standard",
            symbol: .wifi,
            symbolForegroundStyle: (.white, .blue),
            title: "Saved",
            message: ""
        ))
        #expect(presenter.toast?.title == "Saved")

        presenter.hide(id: "standard")
        #expect(presenter.toast?.title == "Alert")

        // Dismissing the persistent toast itself leaves nothing behind.
        presenter.hideCurrent()
        #expect(presenter.toast == nil)
    }

    /// A short pull or a quick flick upwards puts a persistent toast away; a nudge does not.
    @available(iOS 18, *)
    @Test func aSwipeUpDismissesLikeAnExpandedIsland() {
        #expect(ToastView.isDismissSwipe(translation: -40, predictedEndTranslation: -40))
        #expect(ToastView.isDismissSwipe(translation: -10, predictedEndTranslation: -120))
        #expect(!ToastView.isDismissSwipe(translation: -10, predictedEndTranslation: -20))
        #expect(!ToastView.isDismissSwipe(translation: 60, predictedEndTranslation: 120))
    }

    /// VoiceOver can put a persistent toast away too, through a "Close" action.
    @available(iOS 18, *)
    @Test func voiceOverCanCloseAPersistentToast() async {
        var dismissed = 0
        let toast = Toast(
            symbol: .wifi,
            symbolForegroundStyle: (.white, .blue),
            title: "Alert",
            message: "Update now",
            style: .persistent
        )
        let driver = await SwiftUIScreenDriver.show(
            ToastView(toast: toast, isExpanded: true, onFrameChange: nil, onDismiss: { dismissed += 1 }),
            inNavigationStack: false
        )
        defer { driver.close() }

        let actions = await driver.accessibilityActionNames()
        #expect(actions.contains(L10n.closeLabel))
        let performed = await driver.performAccessibilityAction(L10n.closeLabel)
        #expect(performed)
        #expect(dismissed == 1)
    }

    /// VoiceOver's escape gesture puts a persistent toast away too.
    @available(iOS 18, *)
    @Test func voiceOverEscapeClosesAPersistentToast() async {
        var dismissed = 0
        let toast = Toast(
            symbol: .wifi,
            symbolForegroundStyle: (.white, .blue),
            title: "Alert",
            message: "Update now",
            style: .persistent
        )
        let driver = await SwiftUIScreenDriver.show(
            ToastView(toast: toast, isExpanded: true, onFrameChange: nil, onDismiss: { dismissed += 1 }),
            inNavigationStack: false
        )
        defer { driver.close() }

        let escaped = await driver.performAccessibilityEscape(onElementLabelledContaining: "Update now")
        #expect(escaped)
        #expect(dismissed == 1)
    }

    @available(iOS 18, *)
    @Test func windowContentReportsItsFrameAndClosesPersistentToast() async {
        let presenter = ToastPresenter.shared
        presenter.hideCurrent()
        presenter.toastFrame = .zero
        let previousCatalyst = Current.isCatalyst
        Current.isCatalyst = false
        defer {
            presenter.hideCurrent()
            Current.isCatalyst = previousCatalyst
        }
        presenter.show(toast: Toast(
            id: "window-content",
            symbol: .wifi,
            symbolForegroundStyle: (.white, .blue),
            title: "Alert",
            message: "Update now",
            style: .persistent
        ))

        let driver = await SwiftUIScreenDriver.show(ToastWindowContent(), inNavigationStack: false)
        defer { driver.close() }

        await #expect(driver.waitUntil { presenter.toastFrame.width > 0 })
        let actions = await driver.accessibilityActionNames()
        #expect(actions.contains(L10n.closeLabel))
        let performed = await driver.performAccessibilityAction(L10n.closeLabel)
        #expect(performed)
        #expect(presenter.toast == nil)
    }

    @available(iOS 18, *)
    @Test func overlayOutsideAWindowSceneStaysInert() {
        let window = host(Color.clear.toastOverlay(), inScene: false)
        defer { tearDown(window) }
        #expect(window.rootViewController != nil)
    }
}
