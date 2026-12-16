@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// A toast grown from the Dynamic Island at the top center of a phone, and from the corner camera of the
/// outer display of iPhone Duo.
@MainActor
struct ToastSnapshotTests {
    private static let phoneTraits = UITraitCollection(traitsFrom: [
        .init(displayScale: 3),
        .init(horizontalSizeClass: .compact),
        .init(verticalSizeClass: .regular),
        .init(userInterfaceIdiom: .phone),
    ])

    private static let dynamicIslandPhone = ViewImageConfig(
        safeArea: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0),
        size: CGSize(width: 402, height: 874),
        traits: phoneTraits
    )

    /// The outer display of iPhone Duo, with the vertical bar on the right.
    static let duoOuterDisplay = ViewImageConfig(
        safeArea: UIEdgeInsets(top: 0, left: 0, bottom: 34, right: 84),
        size: CGSize(width: 466, height: 678),
        traits: phoneTraits
    )

    /// What the outer display of iPhone Duo reserves with the status bar hidden: the camera in the top-right
    /// corner and the top of the vertical bar.
    static let duoRegions = ReservedRegions(
        frames: [
            CGRect(x: 399.67, y: 29.33, width: 37, height: 37),
            CGRect(x: 382, y: 0, width: 84, height: 82),
        ],
        size: CGSize(width: 466, height: 678)
    )

    @available(iOS 18, *)
    private var toast: Toast {
        Toast(
            symbol: .checkmarkSealFill,
            symbolForegroundStyle: (.white, .green),
            title: "Garage door closed",
            message: "Closed by the evening automation"
        )
    }

    @available(iOS 18, *)
    @Test func testToastWithDynamicIsland() {
        assertLightDarkSnapshots(
            of: ToastView(toast: toast, isExpanded: true),
            layout: .device(config: Self.dynamicIslandPhone)
        )
    }

    @available(iOS 18, *)
    @Test func testToastOnIPhoneDuo() {
        assertLightDarkSnapshots(
            of: ToastView(toast: toast, isExpanded: true, reservedRegions: Self.duoRegions),
            layout: .device(config: Self.duoOuterDisplay)
        )
    }
}
