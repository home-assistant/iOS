@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SnapshotTesting
import SwiftUI
import XCTest

@MainActor
final class OnboardingSheetsTrailingInsetSnapshotTests: XCTestCase {
    private static let iPhoneDuoSize = CGSize(width: 466, height: 678)
    private static let iPhoneDuoLandscapeSize = CGSize(width: 678, height: 466)
    private static let iPhoneDuoVerticalBarInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 84)

    private var clientCertificateSheet: some View {
        ClientCertificateOnboardingView(onImport: { _ in }, onCancel: {})
    }

    private var autoConnectSheet: some View {
        OnboardingAutoConnectView(url: URL(string: "http://homeassistant.local:8123"), onConnect: {})
    }

    func testClientCertificateSheetWithTrailingInsetIsCenteredOnTheDisplay() async {
        assertLightDarkSnapshotsWithTrailingInset(of: clientCertificateSheet, size: Self.iPhoneDuoSize)
        let moved = await trailingInsetMovesContent(of: clientCertificateSheet, size: Self.iPhoneDuoSize)
        XCTAssertFalse(moved)
    }

    func testAutoConnectSheetWithTrailingInsetIsCenteredOnTheDisplay() async {
        assertLightDarkSnapshotsWithTrailingInset(of: autoConnectSheet, size: Self.iPhoneDuoSize)
        let moved = await trailingInsetMovesContent(of: autoConnectSheet, size: Self.iPhoneDuoSize)
        XCTAssertFalse(moved)
    }

    func testClientCertificateSheetInCompactHeightKeepsClearOfTheTrailingInset() async {
        let view = clientCertificateSheet.environment(\.verticalSizeClass, .compact)
        assertLightDarkSnapshotsWithTrailingInset(of: view, size: Self.iPhoneDuoLandscapeSize)
        let moved = await trailingInsetMovesContent(of: view, size: Self.iPhoneDuoLandscapeSize)
        XCTAssertTrue(moved)
    }

    func testAutoConnectSheetInCompactHeightKeepsClearOfTheTrailingInset() async {
        let view = autoConnectSheet.environment(\.verticalSizeClass, .compact)
        assertLightDarkSnapshotsWithTrailingInset(of: view, size: Self.iPhoneDuoLandscapeSize)
        let moved = await trailingInsetMovesContent(of: view, size: Self.iPhoneDuoLandscapeSize)
        XCTAssertTrue(moved)
    }

    private func assertLightDarkSnapshotsWithTrailingInset(
        of view: some View,
        size: CGSize,
        file: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line
    ) {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            let controller = UIHostingController(rootView: view)
            controller.additionalSafeAreaInsets = Self.iPhoneDuoVerticalBarInsets
            assertSnapshot(
                of: controller,
                as: .image(
                    on: ViewImageConfig(safeArea: .zero, size: size, traits: traits),
                    precision: defaultSnapshotPrecision,
                    perceptualPrecision: defaultSnapshotPrecision,
                    traits: traits
                ),
                named: style == .light ? "light" : "dark",
                file: file,
                testName: testName,
                line: line
            )
        }
    }

    private func trailingInsetMovesContent(of view: some View, size: CGSize) async -> Bool {
        let withoutInset = await render(view, size: size, additionalSafeAreaInsets: .zero)
        let withInset = await render(view, size: size, additionalSafeAreaInsets: Self.iPhoneDuoVerticalBarInsets)
        let diffing = Diffing<UIImage>.image(precision: 0.999, perceptualPrecision: 0.98)
        return diffing.diff(withoutInset, withInset) != nil
    }

    private func render(
        _ view: some View,
        size: CGSize,
        additionalSafeAreaInsets: UIEdgeInsets,
        timeout: TimeInterval = 5,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async -> UIImage {
        let controller = UIHostingController(rootView: view)
        controller.additionalSafeAreaInsets = additionalSafeAreaInsets
        let scene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let window = scene.map { UIWindow(windowScene: $0) } ?? UIWindow()
        window.frame = CGRect(origin: .zero, size: size)
        window.rootViewController = controller
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        let deadline = Date().addingTimeInterval(timeout)
        var previous: Data?
        while true {
            window.layoutIfNeeded()
            let image = capture(window)
            let hasDrawn = controller.view.layer.sublayers?.isEmpty == false
            let data = image.pngData()
            if hasDrawn, data != nil, data == previous {
                return image
            }
            if Date() > deadline {
                XCTFail("The sheet did not settle within \(timeout) seconds", file: file, line: line)
                return image
            }
            previous = data
            try? await Task.sleep(for: .milliseconds(20))
        }
    }

    private func capture(_ window: UIWindow) -> UIImage {
        UIGraphicsImageRenderer(bounds: window.bounds).image { context in
            window.layer.render(in: context.cgContext)
        }
    }
}
