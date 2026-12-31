import Foundation
import HADashboardUIKit
@testable import HomeAssistant
import Shared
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// The notifications' screen as it is drawn: a message's picture under its text, and the text of a
/// picture that cannot be had.
@Suite(.sharedState)
@MainActor
struct NativeHomeNotificationsSnapshotTests {
    /// The notifications a screen lists, with nobody behind them.
    private final class Source: ObservableObject, NativeHomeNotificationsSource {
        let notifications: [NativeHomeNotification]
        let serverClient = DashboardServerClient(server: ServerFixture.standard)

        init(_ notifications: [NativeHomeNotification]) {
            self.notifications = notifications
        }
    }

    /// The code Home Assistant draws for pairing a HomeKit bridge, as `/api/homekit/pairingqr` answers.
    private static let pairingCode = Data("""
    <?xml version="1.0" encoding="UTF-8"?>\
    <svg xmlns="http://www.w3.org/2000/svg" height="165" width="165" class="pyqrcode">\
    <path fill="#FFF" d="M0 0h165v165h-165z"/>\
    <path transform="scale(5)" stroke="#000" class="pyqrline" d="M4 4.5h7\
    m2 0h1m1 0h1m1 0h1m4 0h7m-25 1h1m5 0h1m3 0h6m2 0h1m5 0h1m-25 1h1m1 0h3m1 0h1m3 0h1m1 0h2m1 0h2\
    m1 0h1m1 0h3m1 0h1m-25 1h1m1 0h3m1 0h1m4 0h5m2 0h1m1 0h3m1 0h1m-25 1h1m1 0h3m1 0h1m1 0h1m1 0h7\
    m1 0h1m1 0h3m1 0h1m-25 1h1m5 0h1m7 0h2m2 0h1m5 0h1m-25 1h7m1 0h1m1 0h1m1 0h1m1 0h1m1 0h1m1 0h7\
    m-17 1h3m2 0h3m-14 1h2m2 0h4m1 0h4m1 0h3m1 0h1m-18 1h1m3 0h1m2 0h1m2 0h1m1 0h3m-18 1h2m1 0h4\
    m2 0h1m1 0h1m1 0h2m2 0h2m1 0h4m-23 1h4m2 0h4m2 0h2m1 0h1m1 0h1m2 0h1m2 0h1m-25 1h1m2 0h1m2 0h4\
    m1 0h2m1 0h1m2 0h1m1 0h2m1 0h3m-24 1h1m3 0h1m2 0h1m1 0h4m3 0h2m1 0h1m1 0h3m-24 1h3m2 0h3m2 0h3\
    m2 0h1m3 0h4m-24 1h1m2 0h2m2 0h1m1 0h4m1 0h5m3 0h2m-21 1h1m2 0h5m1 0h1m1 0h9m1 0h1m-17 1h2m3 0h1\
    m1 0h2m3 0h2m1 0h1m-24 1h7m1 0h2m2 0h3m1 0h1m1 0h1m1 0h2m1 0h2m-25 1h1m5 0h1m5 0h1m2 0h2m3 0h2\
    m1 0h2m-25 1h1m1 0h3m1 0h1m2 0h3m1 0h2m1 0h6m2 0h1m-25 1h1m1 0h3m1 0h1m1 0h5m1 0h3m1 0h2m1 0h2\
    m1 0h1m-25 1h1m1 0h3m1 0h1m1 0h3m1 0h2m1 0h1m2 0h1m1 0h1m2 0h1m-24 1h1m5 0h1m2 0h1m1 0h1m2 0h4\
    m1 0h2m1 0h1m1 0h1m-25 1h7m2 0h8m4 0h1m2 0h1"/></svg>
    """.utf8)

    /// What HomeKit's bridge and a failed login notify with. Neither says when: the screen writes
    /// that as time gone by since, which no reference can hold.
    private static let notifications: [NativeHomeNotification] = [
        [
            "notification_id": "homekit",
            "title": "HomeKit Pairing",
            "message": "To set up Dashboard Casa:21070 in the Home App, scan the QR code or enter the following "
                + "code:\n### 052-29-848\n![image](/api/homekit/pairingqr?entry-secret)",
        ],
        [
            "notification_id": "http-login",
            "title": "Login attempt failed",
            "message": "Login attempt or request with invalid authentication from **192.168.0.20**. "
                + "See the log for details.\n![The camera at the door](/api/camera_proxy/camera.door)",
        ],
    ].compactMap { NativeHomeNotification(HADashboardValue(any: $0 as [String: Any])) }

    init() {
        HAThemeStore.current = nil
    }

    @Test func aMessagesPictureIsDrawnUnderItsTextAndOneThatCannotBeHadIsItsText() async {
        let pictures = NativeHomeMarkdownPictures(loadRemotePicture: { _ in nil }, loadServerPicture: { path in
            path.hasPrefix("/api/homekit/pairingqr") ? Self.pairingCode : nil
        })
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await PanelSnapshotRenderer.image(
                of: NativeHomeNotificationsView(viewModel: Source(Self.notifications), pictures: pictures)
                    .environment(\.locale, Locale(identifier: "en_US")),
                style: style
            )
            let failure = verifySnapshot(
                of: image,
                as: .image(precision: 0.99, perceptualPrecision: 0.98, scale: PanelSnapshotRenderer.scale),
                named: style == .light ? "light" : "dark"
            )
            if let failure {
                Issue.record(Comment(rawValue: failure))
            }
        }
    }
}
