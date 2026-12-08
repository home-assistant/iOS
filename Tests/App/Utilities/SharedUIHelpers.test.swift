import Foundation
@testable import Shared
import Testing
import UIKit
import UserNotifications

/// UIKit glue in Shared that needs the app host: image assets, dismissing presented view
/// controllers, and the notification center.
@MainActor
struct SharedUIHelpersTests {
    @Test func imageAssetsLoadFromTheSharedBundle() throws {
        let traits = UITraitCollection(userInterfaceStyle: .dark)
        #expect(Asset.logo.image(compatibleWith: traits).size != .zero)
        let image = try #require(UIImage(asset: Asset.casita))
        #expect(image.size == Asset.casita.image.size)
    }

    @Test func dismissingWithNothingPresentedJustCompletes() {
        var completed = false
        UIViewController().dismissAllViewControllersAbove { completed = true }
        #expect(completed)
    }

    @Test func dismissingRemovesTheTopmostPresentedViewController() async throws {
        let scene = try #require(UIApplication.shared.connectedScenes.first as? UIWindowScene)
        let window = UIWindow(windowScene: scene)
        let root = UIViewController()
        window.rootViewController = root
        window.isHidden = false
        defer { window.isHidden = true }
        window.layoutIfNeeded()

        let first = UIViewController()
        await withCheckedContinuation { continuation in
            root.present(first, animated: false) { continuation.resume() }
        }
        await withCheckedContinuation { continuation in
            first.present(UIViewController(), animated: false) { continuation.resume() }
        }
        try #require(first.presentedViewController != nil)

        await withCheckedContinuation { continuation in
            root.dismissAllViewControllersAbove { continuation.resume() }
        }

        #expect(first.presentedViewController == nil)
        await withCheckedContinuation { continuation in
            root.dismiss(animated: false) { continuation.resume() }
        }
    }

    @Test func iconsEncodeTheirNameAndCodePoint() throws {
        let icon = MaterialDesignIcons.homeIcon
        let json = try #require(JSONSerialization.jsonObject(with: JSONEncoder().encode(icon)) as? [String: Any])
        #expect(json["name"] as? String == icon.name)
        #expect(json["unicode"] as? String == icon.unicode)
    }

    @Test func theNotificationCenterIsTheSystemOne() {
        #expect(Current.userNotificationCenter === UNUserNotificationCenter.current())
    }
}
