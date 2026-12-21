import Foundation
import HADashboardUIKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The server's notifications as the native home shows them: the bell in a page's bar, the list it
/// opens and what dismisses them, and the menu beside the bell.
///
/// `.sharedState`: what the views do reaches the server from their own tasks, which see the shared
/// `Current` the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeHomeNotificationsRenderTests {
    @Test func withNoNotificationsTheListSaysSo() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeNotificationsView(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(L10n.NativeHome.Notifications.empty))
        #expect(!labels.contains(L10n.NativeHome.Notifications.dismissAll))
    }

    @Test func theNotificationsAreListedAndDismissedOneOrAllAtOnce() async throws {
        let (stub, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeNotificationsView(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains("Login attempt failed"))
        #expect(driver.rows.count == 2)

        await #expect(driver.swipeToDelete(IndexPath(item: 0, section: 0)))
        let dismissed = await driver.waitUntil { !calls(stub, service: "dismiss").isEmpty }
        #expect(dismissed)
        #expect(calls(stub, service: "dismiss").first?["notification_id"] as? String == "b")

        await #expect(driver.tapButton(titled: L10n.NativeHome.Notifications.dismissAll))
        let dismissedAll = await driver.waitUntil { !calls(stub, service: "dismiss_all").isEmpty }
        #expect(dismissedAll)
    }

    @Test func theBellOpensTheNotificationsAndTheMenuTheSearch() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        let sourceID = NativeHomeMenuItem.newNotificationsSourceID()
        let driver = await SwiftUIScreenDriver.show(
            BarHost(viewModel: viewModel, sourceID: sourceID),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        await #expect(driver.tapBarButton(titled: L10n.NativeHome.Notifications.title))
        #expect(viewModel.router.isShowingNotifications)
        #expect(viewModel.router.notificationsSourceID == sourceID)

        let menu = try #require(driver.menuButtonsInViewOrder.first)
        let titles = await driver.menuItemTitles(of: menu)
        #expect(titles.contains(L10n.NativeHome.Menu.assist))
        #expect(titles.contains("Edit overview"))
        await #expect(driver.chooseMenuItem(L10n.NativeHome.Menu.search, in: menu))
        #expect(viewModel.router.isShowingSearch)
    }

    @Test func theSearchAndTheNotificationsArePresentedOverThePage() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        let driver = await SwiftUIScreenDriver.show(
            PresentationsHost(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }

        viewModel.showSearch()
        let search = await driver.waitUntil { driver.presented != nil }
        #expect(search)
        viewModel.router.isShowingSearch = false
        await driver.waitUntil { driver.presented == nil }

        viewModel.showNotifications(from: "bell")
        let notifications = await driver.waitUntil { driver.presented != nil }
        #expect(notifications)
        driver.host.dismiss(animated: false)
        let closed = await driver.waitUntil { !viewModel.router.isShowingNotifications }
        #expect(closed)
    }

    @Test func notificationsAskedForWithoutTheBellComeUpAsASheet() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        let driver = await SwiftUIScreenDriver.show(
            PresentationsHost(viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer {
            driver.host.dismiss(animated: false)
            driver.close()
        }

        viewModel.showNotifications()

        let presented = await driver.waitUntil { driver.presented != nil }
        #expect(presented)
        #expect(viewModel.router.notificationsSourceID == nil)
    }

    @Test func withoutANamespaceTheBellIsAPlainBarItem() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        let driver = await SwiftUIScreenDriver.show(
            Color.clear.toolbar {
                NativeHomeMenuItem(
                    viewModel: viewModel,
                    editTitle: nil,
                    onEdit: {},
                    notificationsSourceID: NativeHomeMenuItem.newNotificationsSourceID()
                )
            },
            size: CGSize(width: 390, height: 844)
        )
        defer { driver.close() }

        await #expect(driver.tapBarButton(titled: L10n.NativeHome.Notifications.title))
        #expect(viewModel.router.isShowingNotifications)
    }

    @Test func aNotificationSaysWhenItCameWithoutATitleItHasNot() throws {
        let notification = try #require(NativeHomeNotification([
            "notification_id": "a",
            "message": "Backup **done**",
            "created_at": "2026-12-17T08:00:00+00:00",
        ]))
        let driver = SwiftUIScreenDriver(
            List {
                NativeHomeNotificationRow(notification: notification, now: Date(timeIntervalSince1970: 1_797_000_000))
            },
            size: CGSize(width: 390, height: 400),
            inNavigationStack: false
        )
        defer { driver.close() }

        #expect(notification.title == nil)
        #expect(!driver.views(of: UIView.self).isEmpty)
    }

    // MARK: - Helpers

    /// A native home following a server that has two notifications.
    private func notifiedViewModel() async throws -> (NativeHomeStubServer, NativeHomeViewModel) {
        let home = NativeHomeStubServer.homeReply()
        let stub = NativeHomeStubServer.install(
            reply: { request in
                request.type.command == "call_service" ? HAData(value: [String: Any]()) : home(request)
            },
            subscriptions: { request in
                guard request.type.command == "persistent_notification/subscribe" else {
                    return (nil, [])
                }
                return (nil, [HAData(value: [
                    "type": "current",
                    "notifications": [
                        "a": [
                            "notification_id": "a",
                            "title": "Login attempt failed",
                            "message": "From **192.168.0.20**",
                            "created_at": "2026-12-17T08:00:00+00:00",
                        ],
                        "b": [
                            "notification_id": "b",
                            "title": "",
                            "message": "Backup done",
                            "created_at": "2026-12-17T09:00:00.123+00:00",
                        ],
                    ],
                ])])
            }
        )
        let viewModel = NativeHomeViewModel(server: stub.server)
        await viewModel.start()
        for _ in 0 ..< 500 where viewModel.notifications.count < 2 {
            try await Task.sleep(for: .milliseconds(20))
        }
        try #require(viewModel.notifications.count == 2)
        return (stub, viewModel)
    }

    /// The service data of the notification actions sent so far named `service`.
    private func calls(_ stub: NativeHomeStubServer, service: String) -> [[String: Any]] {
        stub.sent("call_service")
            .filter {
                $0.data["domain"] as? String == "persistent_notification" && $0.data["service"] as? String == service
            }
            .map { $0.data["service_data"] as? [String: Any] ?? [:] }
    }

    /// A page's bar with the bell and the menu, in a screen that names the transitions' namespace.
    private struct BarHost: View {
        @Namespace private var namespace
        let viewModel: NativeHomeViewModel
        let sourceID: String

        var body: some View {
            NavigationStack {
                Color.clear
                    .toolbar {
                        NativeHomeMenuItem(
                            viewModel: viewModel,
                            editTitle: "Edit overview",
                            onEdit: {},
                            notificationsSourceID: sourceID
                        )
                    }
            }
            .environment(\.dashboardTransitionNamespace, namespace)
        }
    }

    /// What the native home presents over a page, in a screen that names the transitions' namespace.
    private struct PresentationsHost: View {
        @Namespace private var namespace
        let viewModel: NativeHomeViewModel

        var body: some View {
            Color.clear
                .modifier(NativeHomePresentations(viewModel: viewModel, transitionNamespace: namespace, isOnTop: true))
        }
    }
}
