#if os(iOS)
import Foundation
@testable import HADashboardUI
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// Draws what the renderer draws natively, over the preview home, in light and dark: each card
/// type, a tile with each feature, and the details of an entity of each domain with controls.
///
/// References were recorded on an iPhone 17 simulator running iOS 27.0, the one CI pins in
/// `fastlane/lanes/testing.rb`. Other devices and OS versions draw text and shadows slightly differently, so
/// re-record on that pair. To record, set
/// `SNAPSHOT_TESTING_RECORD=all` in the test scheme's environment (or pass `record: .all` below),
/// run the tests once, and run them again without it to confirm the new references.
///
/// One at a time: each view is drawn in a window of its own while it settles.
@Suite(.serialized)
@MainActor
struct DashboardRendererSnapshotTests {
    /// The same image, drawn on the same simulator, comes back identical; a little room is left
    /// for anti-aliasing.
    private static let precision: Float = 0.99
    private static let perceptualPrecision: Float = 0.98

    private static let timeZone = TimeZone(identifier: "UTC") ?? .gmt

    private let context = DashboardSnapshotFixtures.context

    init() {
        NSTimeZone.default = Self.timeZone
        // Drawn in the default colours, whatever palette another test or a host app left behind.
        HAThemeStore.current = nil
    }

    @Test(arguments: DashboardSnapshotCard.allCases)
    func card(_ card: DashboardSnapshotCard) async {
        await assertLightAndDark(named: card.rawValue) {
            DashboardCardView(card: DashboardPreviewFixtures.card(yaml: card.yaml))
        }
    }

    @Test(arguments: DashboardSnapshotFeature.allCases)
    func tileFeature(_ feature: DashboardSnapshotFeature) async {
        await assertLightAndDark(named: feature.rawValue) {
            DashboardCardView(card: DashboardPreviewFixtures.card(yaml: feature.yaml))
        }
    }

    @Test(arguments: DashboardSnapshotMoreInfo.allCases)
    func moreInfo(_ target: DashboardSnapshotMoreInfo) async {
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await DashboardSnapshotRenderer.image(
                of: DashboardMoreInfoView(entity: context.states.observable(for: target.rawValue), onClose: {})
                    .environmentObject(context)
                    .environment(\.locale, Locale(identifier: "en_US"))
                    .environment(\.timeZone, Self.timeZone),
                style: style,
                width: DashboardSnapshotRenderer.phone.width,
                height: DashboardSnapshotRenderer.phone.height
            )
            assert(image, named: "\(target.rawValue)-\(Self.name(of: style))")
        }
    }

    /// Draws a card on the dashboard's background, at the width it takes on a phone.
    private func assertLightAndDark(
        named name: String,
        testName: String = #function,
        @ViewBuilder card: () -> some View
    ) async {
        let view = card()
            .frame(width: DashboardSnapshotRenderer.cardWidth)
            .padding(DesignSystem.Spaces.two)
            .background(FrontendColors.primaryBackgroundColor.color)
            .environmentObject(context)
            .environment(\.locale, Locale(identifier: "en_US"))
            .environment(\.timeZone, Self.timeZone)
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await DashboardSnapshotRenderer.image(
                of: view,
                style: style,
                width: DashboardSnapshotRenderer.cardWidth + 2 * DesignSystem.Spaces.two
            )
            assert(image, named: "\(name)-\(Self.name(of: style))", testName: testName)
        }
    }

    private func assert(
        _ image: UIImage,
        named name: String,
        fileID: StaticString = #fileID,
        filePath: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line,
        column: UInt = #column
    ) {
        assertSnapshot(
            of: image,
            as: .image(
                precision: Self.precision,
                perceptualPrecision: Self.perceptualPrecision,
                scale: DashboardSnapshotRenderer.scale
            ),
            named: name,
            fileID: fileID,
            file: filePath,
            testName: testName,
            line: line,
            column: column
        )
    }

    private static func name(of style: UIUserInterfaceStyle) -> String {
        style == .light ? "light" : "dark"
    }
}
#endif
