@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import XCTest

@MainActor
final class DashboardPreviewViewTests: XCTestCase {
    private let portrait = CGSize(width: 390, height: 844)

    private func preview(
        _ color: UIColor = .systemBlue,
        size: CGSize? = nil,
        date: Date = Date()
    ) -> DashboardPreviewStore.Preview {
        let bounds = CGRect(origin: .zero, size: size ?? portrait)
        let image = UIGraphicsImageRenderer(bounds: bounds).image { context in
            color.setFill()
            context.fill(bounds)
        }
        return .init(image: image, savedAt: date, windowSize: bounds.size)
    }

    func testSameProportionsDoNotMeanSameLayout() {
        let large = CGSize(width: 1024, height: 1366)
        let small = CGSize(width: 512, height: 683)
        let picture = preview(size: large)
        XCTAssertTrue(picture.matches(large))
        XCTAssertFalse(picture.matches(small))
    }

    func testStatusBarIsAllowedButAnOldLandscapeImageIsNot() {
        let tall = preview(size: CGSize(width: 390, height: 785))
        let wide = preview(size: CGSize(width: 844, height: 390))
        let cropped = DashboardPreviewStore.Preview(image: tall.image, savedAt: Date(), windowSize: portrait)
        let rotated = DashboardPreviewStore.Preview(image: wide.image, savedAt: Date(), windowSize: portrait)
        XCTAssertTrue(cropped.matches(portrait))
        XCTAssertFalse(rotated.matches(portrait))
    }

    func testSavedImageIsHiddenWhileTheWindowChangesShape() throws {
        let now = Date()
        func render(_ color: UIColor, in size: CGSize) throws -> Data {
            let view = DashboardPreviewView(preview: preview(color, date: now), dismiss: {})
                .frame(width: size.width, height: size.height)
            return try XCTUnwrap(ImageRenderer(content: view).uiImage?.pngData())
        }
        let landscape = CGSize(width: 844, height: 390)
        XCTAssertNotEqual(try render(.red, in: portrait), try render(.blue, in: portrait))
        XCTAssertEqual(try render(.red, in: landscape), try render(.blue, in: landscape))
    }

    func testOnlyAMatchingPreviewFinishesTheLaunchTransition() async {
        let splash = LaunchSplashOverlayState()
        splash.registerDestinationLogoFrame(CGRect(x: 120, y: 240, width: 90, height: 90))
        let initialPhase = splash.phase
        let view = DashboardPreviewView(preview: preview(), launchSplash: splash, dismiss: {})
        let landscape = CGSize(width: portrait.height, height: portrait.width)
        let rotated = await SwiftUIScreenDriver.show(view, size: landscape, inNavigationStack: false)
        XCTAssertEqual(splash.phase, initialPhase)
        rotated.close()

        let matching = await SwiftUIScreenDriver.show(view, size: portrait, inNavigationStack: false)
        defer { matching.close() }
        XCTAssertEqual(splash.phase, .finished)
        splash.registerDestinationLogoFrame(CGRect(x: 160, y: 290, width: 90, height: 90))
        XCTAssertEqual(splash.phase, .finished)
    }

    func testImageFromYesterdayIncludesTheDate() async throws {
        let date = Date(timeIntervalSince1970: 1_767_268_800)
        let oldDate = Current.date
        defer { Current.date = oldDate }
        Current.date = { date.addingTimeInterval(23 * 60 * 60) }
        let driver = await SwiftUIScreenDriver.show(
            DashboardPreviewView(preview: preview(date: date), dismiss: {}),
            size: portrait,
            inNavigationStack: false
        )
        defer { driver.close() }
        let labels = await driver.accessibilityLabels()
        let timestamp = date.formatted(.dateTime.day().month().hour().minute())
        XCTAssertTrue(labels.contains { $0.contains(timestamp) }, "\(labels)")
    }

    func testPreviewExpiresWithoutHidingTheNormalLoader() async {
        let deadline = expectation(description: "Hand control back to the connection screen")
        let now = Date()
        let oldDate = Current.date
        defer { Current.date = oldDate }
        Current.date = { now }
        let view = DashboardPreviewView(
            preview: preview(date: now.addingTimeInterval(-86399.8)),
            dismiss: { deadline.fulfill() }
        )
        let driver = await SwiftUIScreenDriver.show(view, size: portrait, inNavigationStack: false)
        defer { driver.close() }
        await fulfillment(of: [deadline], timeout: 4)
    }

    func testResizingDoesNotCoverTheRecoveryControlsAfterTheDeadline() throws {
        let deadline = Date().addingTimeInterval(-1)
        func render(_ color: UIColor) throws -> Data {
            let view = DashboardPreviewView(preview: preview(color), deadline: deadline, dismiss: {})
                .frame(width: portrait.width, height: portrait.height)
            return try XCTUnwrap(ImageRenderer(content: view).uiImage?.pngData())
        }
        XCTAssertEqual(try render(.red), try render(.blue))
    }

    func testPreviewLightAndDark() throws {
        // A fixed image makes it obvious if the loading screen stretches or covers a card.
        let size = CGSize(width: 320, height: 216)
        let dashboard = VStack(alignment: .leading, spacing: 12) {
            Text("Home").font(.title2.bold())
            HStack(spacing: 10) {
                ForEach(["Kitchen", "Living room"], id: \.self) { room in
                    VStack(alignment: .leading, spacing: 5) {
                        Circle().fill(Color.cyan).frame(width: 18, height: 18)
                        Text(room).bold()
                        Text("22 °C").foregroundStyle(.secondary)
                    }
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(12)
                    .background(.white.opacity(0.10), in: RoundedRectangle(cornerRadius: 16))
                }
            }
        }
        .padding(12)
        .frame(width: size.width, height: size.height, alignment: .bottom)
        .background(Color(white: 0.08))
        .environment(\.colorScheme, .dark)
        let renderer = ImageRenderer(content: dashboard)
        renderer.scale = 3
        let picture = try DashboardPreviewStore.Preview(
            image: XCTUnwrap(renderer.uiImage),
            savedAt: Date(timeIntervalSince1970: 1_767_268_800),
            windowSize: size
        )
        let oldDate = Current.date
        defer { Current.date = oldDate }
        Current.date = { picture.savedAt }
        assertLightDarkSnapshots(
            of: DashboardPreviewView(preview: picture, dismiss: {})
                .environment(\.locale, Locale(identifier: "en_US"))
                .environment(\.timeZone, .gmt),
            layout: .fixed(width: size.width, height: size.height),
            named: "dashboard-preview"
        )
    }
}
