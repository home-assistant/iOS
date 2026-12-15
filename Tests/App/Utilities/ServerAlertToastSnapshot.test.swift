@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// The toast a server alert shows from iOS 18: two lines of message and a "Learn more" link, grown
/// from the Dynamic Island on phones that have one and dropped below the status bar on the others.
@MainActor
struct ServerAlertToastSnapshotTests {
    /// A phone with a Dynamic Island: its top safe area is what the toast reads to grow from it.
    private static let dynamicIslandPhone = ViewImageConfig(
        safeArea: UIEdgeInsets(top: 62, left: 0, bottom: 34, right: 0),
        size: CGSize(width: 402, height: 874),
        traits: UITraitCollection(traitsFrom: [
            .init(displayScale: 3),
            .init(horizontalSizeClass: .compact),
            .init(verticalSizeClass: .regular),
            .init(userInterfaceIdiom: .phone),
        ])
    )

    /// A Mac window: no Dynamic Island, and a close button since there is no swipe to dismiss with.
    private static let macWindow = ViewImageConfig(
        safeArea: UIEdgeInsets(top: 28, left: 0, bottom: 0, right: 0),
        size: CGSize(width: 600, height: 240),
        traits: UITraitCollection(traitsFrom: [.init(displayScale: 2), .init(userInterfaceIdiom: .mac)])
    )

    @available(iOS 18, *)
    private var alert: Toast {
        Toast(
            id: "orjson",
            symbol: .exclamationmarkTriangleFill,
            symbolForegroundStyle: (.white, .orange),
            title: L10n.Alerts.ServerAlert.title,
            message: "Update Home Assistant Core to 2026.12.2 or later as soon as possible to address critical security vulnerabilities in orjson.",
            action: {},
            actionTitle: L10n.SettingsDetails.learnMore,
            style: .persistent
        )
    }

    @available(iOS 18, *)
    private var toast: some View {
        toastView(showsCloseButton: false)
    }

    @available(iOS 18, *)
    private func toastView(showsCloseButton: Bool) -> some View {
        ToastView(
            toast: alert,
            isExpanded: true,
            onFrameChange: nil,
            onDismiss: {},
            showsCloseButton: showsCloseButton
        )
    }

    @available(iOS 18, *)
    @Test func testServerAlertToastWithDynamicIsland() {
        assertLightDarkSnapshots(of: toast, layout: .device(config: Self.dynamicIslandPhone))
    }

    @available(iOS 18, *)
    @Test func testServerAlertToastOnMac() {
        assertLightDarkSnapshots(of: toastView(showsCloseButton: true), layout: .device(config: Self.macWindow))
    }

    @available(iOS 18, *)
    @Test func testServerAlertToastWithoutDynamicIsland() {
        assertLightDarkSnapshots(of: toast, layout: .device(config: .iPhoneSe))
    }

    @available(iOS 18, *)
    @Test func testServerAlertToastOnIPhoneDuo() {
        assertLightDarkSnapshots(
            of: ToastView(toast: alert, isExpanded: true, reservedRegions: ToastSnapshotTests.duoRegions),
            layout: .device(config: ToastSnapshotTests.duoOuterDisplay)
        )
    }
}
