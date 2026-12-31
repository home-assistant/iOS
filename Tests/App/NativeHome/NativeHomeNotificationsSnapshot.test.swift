import Foundation
import HADashboardUIKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The notifications as they are drawn, a message's picture under its text.
///
/// The rows are drawn on their own, without the list and the bar around them, which the system draws
/// differently from one machine to the next.
@MainActor
struct NativeHomeNotificationsSnapshotTests {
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

    /// What HomeKit's bridge and a failed login notify with, an hour before ``now``.
    private static let notifications: [NativeHomeNotification] = [
        [
            "notification_id": "homekit",
            "title": "HomeKit Pairing",
            "message": "To set up Dashboard Casa:21070 in the Home App, scan the QR code or enter the following "
                + "code:\n### 052-29-848\n![image](/api/homekit/pairingqr?entry-secret)",
            "created_at": "2026-12-17T08:00:00+00:00",
        ],
        [
            "notification_id": "http-login",
            "title": "Login attempt failed",
            "message": "Login attempt or request with invalid authentication from **192.168.0.20**. "
                + "See the log for details.",
            "created_at": "2026-12-17T08:00:00+00:00",
        ],
    ].compactMap { NativeHomeNotification(HADashboardValue(any: $0 as [String: Any])) }

    /// 2026-12-17 09:00 UTC.
    private static let now = Date(timeIntervalSince1970: 1_797_498_000)

    init() {
        HAThemeStore.current = nil
    }

    @Test func aMessagesPictureIsDrawnUnderItsText() async {
        let pictures = NativeHomeMarkdownPictures(loadRemotePicture: { _ in nil }, loadServerPicture: { _ in
            Self.pairingCode
        })
        // Fetched before the rows are drawn: a picture at hand is drawn at once.
        _ = await pictures.picture(at: "/api/homekit/pairingqr?entry-secret")
        let loader = HAMarkdownImageLoader(cached: pictures.loader.cachedImage(at:), load: { _ in nil })

        assertLightDarkSnapshots(
            of: VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                ForEach(Self.notifications) { notification in
                    NativeHomeNotificationRow(notification: notification, now: Self.now)
                    Divider()
                }
            }
            .padding()
            .background(Color(uiColor: .systemBackground))
            .environment(\.haMarkdownImageLoader, loader)
            .environment(\.locale, Locale(identifier: "en_US")),
            drawHierarchyInKeyWindow: true,
            layout: .fixed(width: 390, height: 520)
        )
    }
}
