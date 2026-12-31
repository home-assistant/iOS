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
        #expect(labels.contains(FrontendStrings.uiNotificationDrawerEmpty))
        #expect(!labels.contains(FrontendStrings.uiNotificationDrawerDismissAll))
        #expect(!labels.contains(L10n.NativeHome.Notifications.swipeToDismiss))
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
        // Under the list, how one is dismissed.
        #expect(labels.contains(L10n.NativeHome.Notifications.swipeToDismiss))
        #expect(!labels.contains(L10n.NativeHome.Notifications.swipeToDismissRightToLeft))

        await #expect(driver.swipeToDelete(IndexPath(item: 0, section: 0)))
        let dismissed = await driver.waitUntil { !calls(stub, service: "dismiss").isEmpty }
        #expect(dismissed)
        #expect(calls(stub, service: "dismiss").first?["notification_id"] as? String == "b")

        await #expect(driver.tapButton(titled: FrontendStrings.uiNotificationDrawerDismissAll))
        let dismissedAll = await driver.waitUntil { !calls(stub, service: "dismiss_all").isEmpty }
        #expect(dismissedAll)
    }

    /// The count is drawn over the bell, at its top on the far side, in the accent colour of the theme.
    @Test func theCountIsDrawnOverTheBellInTheAccentColour() async throws {
        let (_, notified) = try await notifiedViewModel()
        defer { notified.stop() }
        let quiet = await NativeHomeStubServer.install().loadedViewModel()
        defer { quiet.stop() }
        // Once they are loaded, which draws them in the server's theme.
        let previous = HAThemeStore.current
        HAThemeStore.current = HAThemePalette(
            id: "picked",
            light: ["accent-color": HAThemeRGBA(red: 0, green: 255, blue: 0)],
            dark: [:]
        )
        defer { HAThemeStore.current = previous }

        let badge = try #require(greenArea(of: notified))
        #expect(badge.minX > 0.4)
        #expect(badge.maxY < 0.6)
        #expect(greenArea(of: quiet) == nil)
    }

    /// Where the bell is green, as parts of its picture; `nil` where it is not.
    private func greenArea(of viewModel: NativeHomeViewModel) -> CGRect? {
        let renderer = ImageRenderer(
            content: NativeHomeNotificationsButton(viewModel: viewModel)
                .padding(16)
                .environment(\.colorScheme, .light)
        )
        guard let image = renderer.cgImage else {
            return nil
        }
        let width = image.width, height = image.height
        var pixels = [UInt8](repeating: 0, count: width * height * 4)
        let context = CGContext(
            data: &pixels,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: CGColorSpace(name: CGColorSpace.sRGB) ?? CGColorSpaceCreateDeviceRGB(),
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
        )
        context?.draw(image, in: CGRect(x: 0, y: 0, width: width, height: height))
        var area: CGRect?
        for index in 0 ..< width * height
            where pixels[index * 4] < 60 && pixels[index * 4 + 1] > 200 && pixels[index * 4 + 2] < 60 {
            let pixel = CGRect(
                x: CGFloat(index % width) / CGFloat(width),
                y: CGFloat(index / width) / CGFloat(height),
                width: 1 / CGFloat(width),
                height: 1 / CGFloat(height)
            )
            area = area?.union(pixel) ?? pixel
        }
        return area
    }

    /// A row is swiped from its trailing edge: to the right where text runs from the right.
    @Test func whereTextRunsFromTheRightTheListSaysToSwipeRight() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeNotificationsView(viewModel: viewModel)
                .environment(\.layoutDirection, .rightToLeft),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let labels = await driver.accessibilityLabels()
        #expect(labels.contains(L10n.NativeHome.Notifications.swipeToDismissRightToLeft))
        #expect(!labels.contains(L10n.NativeHome.Notifications.swipeToDismiss))
    }

    /// On a wide screen each action is a button of the bar's own, called by its name.
    @Test(arguments: [true, false])
    func theBellOpensTheNotificationsAndTheBarsButtonsTheirScreens(usesLegacyItems: Bool) async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        let sourceID = NativeHomeMenuItem.newNotificationsSourceID()
        var edits = 0
        let driver = await SwiftUIScreenDriver.show(
            BarHost(
                viewModel: viewModel,
                sourceID: sourceID,
                usesLegacyItems: usesLegacyItems,
                isWide: true,
                onEdit: { edits += 1 }
            ),
            size: CGSize(width: 1024, height: 768),
            inNavigationStack: false
        )
        defer { driver.close() }

        await #expect(driver.tapBarButton(titled: FrontendStrings.uiNotificationDrawerTitle))
        #expect(viewModel.router.isShowingNotifications)
        #expect(viewModel.router.notificationsSourceID == sourceID)

        await #expect(driver.tapBarButton(titled: "Edit overview"))
        #expect(edits == 1)
        await #expect(driver.tapBarButton(titled: FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant))
        #expect(viewModel.router.isShowingSearch)
        await #expect(driver.tapBarButton(titled: FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist))
        #expect(viewModel.router.assist != nil)
        #expect(driver.menuButtonsInViewOrder.isEmpty)
    }

    /// On a narrow screen Assist and the editor are in the bar's own overflow menu, and the rest
    /// stay buttons.
    @available(iOS 27.0, *)
    @Test func onANarrowScreenAssistAndTheEditorAreInTheOverflowMenu() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        var edits = 0
        let driver = await SwiftUIScreenDriver.show(
            BarHost(viewModel: viewModel, sourceID: "bell", onEdit: { edits += 1 }),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let titles = driver.barButtons.compactMap { $0.title ?? $0.accessibilityLabel }
        #expect(titles.contains(FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant))
        #expect(!titles.contains(FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist))
        #expect(!titles.contains("Edit overview"))

        let rows = await driver.overflowMenuActions().map(\.title)
        #expect(rows == [FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist, "Edit overview"])
        await #expect(driver.chooseOverflowMenuItem("Edit overview"))
        #expect(edits == 1)
        await #expect(driver.chooseOverflowMenuItem(FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist))
        #expect(viewModel.router.assist != nil)
    }

    /// Where the bars are in a column at the side, the system's menu would be there: Assist and the
    /// editor are in one of the page's own, beside the "+".
    @available(iOS 27.0, *)
    @Test func overAVerticalBarAssistAndTheEditorAreInAMenuOfThePage() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        var edits = 0
        let driver = await SwiftUIScreenDriver.show(
            BarHost(viewModel: viewModel, sourceID: "bell", tabBarHasSearch: true, onEdit: { edits += 1 })
                .environment(\.nativeHomeHasVerticalBar, true),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let menu = try #require(driver.menuButtonsInViewOrder.first)
        let titles = await driver.menuItemTitles(of: menu)
        #expect(titles == [FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist, "Edit overview"])
        await #expect(driver.chooseMenuItem("Edit overview", in: menu))
        #expect(edits == 1)
        await #expect(driver.overflowMenuActions().isEmpty)
    }

    /// A bar that starts with a close button has less room, and the search is in the menu as well.
    @available(iOS 27.0, *)
    @Test func onANarrowScreenWithACloseButtonTheSearchIsInTheOverflowMenuToo() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        let driver = await SwiftUIScreenDriver.show(
            BarHost(viewModel: viewModel, sourceID: "bell", onEdit: {})
                .environment(\.dashboardBarHasLeadingItems, true),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let titles = driver.barButtons.compactMap { $0.title ?? $0.accessibilityLabel }
        #expect(!titles.contains(FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant))
        let rows = await driver.overflowMenuActions().map(\.title)
        #expect(rows == [
            FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant,
            FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist,
            "Edit overview",
        ])
        await #expect(driver.chooseOverflowMenuItem(FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant))
        #expect(viewModel.router.isShowingSearch)
    }

    /// Over a tab bar that has the search tab, the bar above does not offer the search again.
    @Test func overATabBarWithTheSearchTabTheBarHasNoSearch() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        let driver = await SwiftUIScreenDriver.show(
            BarHost(viewModel: viewModel, sourceID: "bell", tabBarHasSearch: true, isWide: true),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        await #expect(!driver.tapBarButton(titled: FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant))
        await #expect(driver.tapBarButton(titled: "Edit overview"))
        #expect(!viewModel.router.isShowingSearch)
    }

    /// Where the bar has no overflow of its own, a narrow screen has the actions in one menu beside the
    /// bell.
    @Test func theActionsAreInOneMenuWhereTheBarHasNoOverflow() async throws {
        let (_, viewModel) = try await notifiedViewModel()
        defer { viewModel.stop() }
        var edits = 0
        let driver = await SwiftUIScreenDriver.show(
            BarHost(viewModel: viewModel, sourceID: "bell", usesLegacyItems: true, onEdit: { edits += 1 }),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        let menu = try #require(driver.menuButtonsInViewOrder.first)
        let titles = await driver.menuItemTitles(of: menu)
        #expect(titles == [
            FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant,
            FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist,
            "Edit overview",
        ])
        await #expect(driver.chooseMenuItem("Edit overview", in: menu))
        #expect(edits == 1)
        await #expect(driver.chooseMenuItem(FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant, in: menu))
        #expect(viewModel.router.isShowingSearch)
        await #expect(driver.chooseMenuItem(FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist, in: menu))
        #expect(viewModel.router.assist != nil)

        await #expect(driver.tapBarButton(titled: FrontendStrings.uiNotificationDrawerTitle))
        #expect(viewModel.router.isShowingNotifications)
    }

    /// On a page that offers it, the bar has a menu of what can be added.
    @Test(arguments: [true, false])
    func theBarAddsToHomeAssistant(usesLegacyItems: Bool) async throws {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        defer { viewModel.stop() }
        let driver = await SwiftUIScreenDriver.show(
            BarHost(
                viewModel: viewModel,
                sourceID: "bell",
                usesLegacyItems: usesLegacyItems,
                offersAdding: true
            ),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        if #available(iOS 27.0, *), !usesLegacyItems {
            // A bar button of its own, whose menu the system fills as it opens.
            let button = driver.barButtons.first {
                $0.title == FrontendStrings.uiPanelLovelaceMenuAdd || $0.accessibilityLabel == FrontendStrings
                    .uiPanelLovelaceMenuAdd
            }
            #expect(button?.menu != nil)
        } else {
            let menu = try #require(driver.menuButtonsInViewOrder.first)
            let titles = await driver.menuItemTitles(of: menu)
            #expect(titles.starts(with: NativeHomeAddition.allCases.map(\.title)))
            await #expect(driver.chooseMenuItem(FrontendStrings.uiPanelLovelaceMenuCreateArea, in: menu))
            #expect(viewModel.router.addition == .area)
        }
    }

    @Test(arguments: NativeHomeAddition.allCases)
    func whatIsAddedIsPresentedOverThePage(addition: NativeHomeAddition) async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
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

        viewModel.router.addition = addition
        let presented = await driver.waitUntil { driver.presented != nil }
        #expect(presented)
        driver.host.dismiss(animated: false)
        let closed = await driver.waitUntil { viewModel.router.addition == nil }
        #expect(closed)
    }

    /// With nothing to offer there is no menu: its place is the spinner's.
    @Test func withNoActionsThereIsNoMenu() async {
        let viewModel = await NativeHomeStubServer.install().loadedViewModel()
        defer { viewModel.stop() }
        let driver = await SwiftUIScreenDriver.show(
            NativeHomeActionsMenu(viewModel: viewModel, actions: [], editTitle: nil, onEdit: {}),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        defer { driver.close() }

        #expect(driver.menuButtonsInViewOrder.isEmpty)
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

        await #expect(driver.tapBarButton(titled: FrontendStrings.uiNotificationDrawerTitle))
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
        var tabBarHasSearch = false
        var usesLegacyItems = false
        var isWide = false
        var offersAdding = false
        var onEdit: () -> Void = {}

        var body: some View {
            NavigationStack {
                Color.clear
                    .toolbar {
                        NativeHomeMenuItem(
                            viewModel: viewModel,
                            editTitle: "Edit overview",
                            onEdit: onEdit,
                            notificationsSourceID: sourceID,
                            offersAdding: offersAdding,
                            usesLegacyItems: usesLegacyItems
                        )
                    }
                    .environment(\.horizontalSizeClass, isWide ? .regular : .compact)
            }
            .environment(\.dashboardTransitionNamespace, namespace)
            .environment(\.nativeHomeTabBarHasSearch, tabBarHasSearch)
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
