import Combine
import Foundation
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Lays the native home's pages out in a window, as the tab bar hosts them, against a stub server:
/// the home dashboard, the user's own dashboards with each way of picking their views, the pages
/// with no native version, and what a tap presents over them.
///
/// `.sharedState`: installs a server in `Current`, swaps `Current.entityComponentIcons`, writes the
/// native home's configuration to the standard defaults, and draws in a window of its own.
@Suite(.sharedState)
@MainActor
struct NativeHomePageRenderTests {
    // MARK: - The home dashboard

    @Test func theHomeIsDrawnAndItsBarOffersAssistAndEditing() async throws {
        try await withPage(address: "/home", isWide: true) { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            await driver.settle()

            let titles = await barActionTitles(in: driver)
            #expect(titles.contains(FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist))
            #expect(titles.contains(FrontendStrings.uiPanelLovelaceMenuEditOverview))
            // Shown without a tab bar, the page offers the search itself.
            #expect(titles.contains(FrontendStrings.uiPanelLovelaceMenuSearchHomeAssistant))

            // The home's editor is the app's own.
            let editPicked = await pickBarAction(FrontendStrings.uiPanelLovelaceMenuEditOverview, in: driver)
            #expect(editPicked)
            let editing = await driver.waitUntil { viewModel.router.isEditingHome }
            #expect(editing)
            #expect(viewModel.router.unsupportedAction == nil)
            viewModel.router.isEditingHome = false
            await driver.waitUntil { driver.presented == nil }

            let assistPicked = await pickBarAction(
                FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist,
                in: driver
            )
            #expect(assistPicked)
            let assist = await driver.waitUntil { driver.presented != nil }
            #expect(assist)
            viewModel.router.assist = nil
            let closed = await driver.waitUntil { driver.presented == nil }
            #expect(closed)
        }
    }

    @Test func pullingTheHomeDownReadsItAgain() async throws {
        // The home is read before the page is shown: a scroll view that takes the place of the
        // empty page in a window of a test's own comes up without the control the driver pulls.
        try await withPage(address: "/home", preloading: ["rooms"]) { stub, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            await driver.settle()
            let reads = stub.connection.sentCommands.filter { $0 == "config/area_registry/list" }.count

            let pulled = await refresh(driver)
            #expect(pulled)
            let readAgain = await driver.waitUntil {
                stub.connection.sentCommands.filter { $0 == "config/area_registry/list" }.count > reads
            }
            #expect(readAgain)
        }
    }

    /// Pushed in the pass that tells the page of the link, the view was on the stack but not drawn
    /// until something else on the page changed.
    @Test func aLinkIsPushedAfterThePassThatTellsOfIt() async throws {
        try await withPage(address: "/home") { _, viewModel, driver, address in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            await driver.settle()

            // In a pass of SwiftUI's, its own code is under whoever pushes.
            var isPushedInAPass: Bool?
            let pushes = viewModel.router.$path.sink { path in
                if path == ["areas-kitchen"], isPushedInAPass == nil {
                    isPushedInAPass = Thread.callStackSymbols.contains { $0.contains("SwiftUICore") }
                }
            }
            defer { pushes.cancel() }
            address.value = "/home/areas-kitchen"
            let pushed = await driver.waitUntil { viewModel.router.path == ["areas-kitchen"] && driver.depth == 2 }
            #expect(pushed)
            #expect(isPushedInAPass == false)
        }
    }

    @Test func aViewOfTheHomeIsPushedAndFollowsTheAddress() async throws {
        try await withPage(address: "/home", isWide: true) { _, viewModel, driver, address in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)

            address.value = "/home/areas-kitchen"
            let pushed = await driver.waitUntil { viewModel.router.path == ["areas-kitchen"] && driver.depth == 2 }
            #expect(pushed)
            // The pushed view has the page's bar, with its own edit entry.
            var titles: [String] = []
            for _ in 0 ..< 100 where !titles.contains(FrontendStrings.uiPanelLovelaceMenuEditArea) {
                titles = await barActionTitles(in: driver)
            }
            #expect(titles.contains(FrontendStrings.uiPanelLovelaceMenuEditArea))

            // A screen of one of the user's dashboards pushed over the home.
            viewModel.router.path.append("/rooms/second")
            let dashboard = await driver
                .waitUntil { driver.depth == 3 && viewModel.isDashboardLoaded(urlPath: "rooms") }
            #expect(dashboard)

            // Back on the overview, the page the app is on is the home again.
            viewModel.router.path = []
            let back = await driver.waitUntil { address.value == "/home" }
            #expect(back)
        }
    }

    @Test func aHomeThatCouldNotBeReadIsTriedAgain() async throws {
        try await withPage(address: "/home", failing: ["config/area_registry/list"]) { stub, viewModel, driver, _ in
            let failed = await driver.waitUntil { viewModel.hasFailed }
            try #require(failed)
            stub.failing = []

            let retried = await driver.tapButton(titled: FrontendStrings.uiCommonRetry)
            #expect(retried)
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            #expect(drawn)
        }
    }

    @Test func theBarSaysTheServerIsOutOfReachWithAWayToReachForIt() async throws {
        try await withDisconnectedStyle(.barButton) {
            try await withPage(address: "/home", failing: ["config/area_registry/list"]) { stub, viewModel, driver, _ in
                let failed = await driver.waitUntil { viewModel.connectionStatus == .disconnected }
                try #require(failed)

                let opened = await driver.tapButton(titled: L10n.NativeHome.Connection.Lost.title)
                #expect(opened)
                let shown = await driver.waitUntil { driver.presented != nil }
                try #require(shown)

                stub.failing = []
                let retried = await driver.tapButton(
                    titled: FrontendStrings.uiCommonRetry,
                    in: driver.presented?.view
                )
                #expect(retried)
                let connected = await driver.waitUntil { viewModel.connectionStatus == .connected }
                #expect(connected)
            }
        }
    }

    @Test func thePagesSayUnderTheirTitleThatTheServerIsOutOfReach() async throws {
        try await withDisconnectedStyle(.subtitle) {
            try await withPage(address: "/home", failing: ["config/area_registry/list"]) { stub, viewModel, driver, _ in
                let failed = await driver.waitUntil { viewModel.connectionStatus == .disconnected }
                try #require(failed)
                let labels = await driver.accessibilityLabels()
                #expect(labels.contains { $0.contains(L10n.NativeHome.Connection.Lost.subtitle) })

                stub.failing = []
                await viewModel.reconnect()
                // The bar draws its title again a moment after the server is back.
                var isStillSaid = true
                let deadline = Date().addingTimeInterval(10)
                while isStillSaid, Date() < deadline {
                    isStillSaid = await driver.accessibilityLabels()
                        .contains { $0.contains(L10n.NativeHome.Connection.Lost.subtitle) }
                }
                #expect(viewModel.connectionStatus == .connected)
                #expect(!isStillSaid)
            }
        }
    }

    // MARK: - What a tap presents

    @Test func anAreaOpensInASheetOverTheHome() async throws {
        try await withPage(address: "/home") { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)

            viewModel.router.navigate(to: "areas-kitchen")
            let sheet = await driver.waitUntil { driver.presented != nil }
            #expect(sheet)
            #expect(viewModel.router.areaSheet?.route == "areas-kitchen")

            // A view of a user's dashboard is pushed inside the sheet.
            viewModel.router.sheetPath.append("/rooms/main")
            let pushed = await driver.waitUntil { driver.depth == 2 }
            #expect(pushed)

            viewModel.router.areaSheet = nil
            let closed = await driver.waitUntil { driver.presented == nil }
            #expect(closed)
        }
    }

    /// An automation is edited over the whole screen, over a sheet too, and what its editor asks
    /// for is pushed inside it or presented over it.
    @Test(arguments: [false, true])
    func anAutomationsEditorCoversTheScreen(isOverASheet: Bool) async throws {
        try await withPage(address: "/home") { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            if isOverASheet {
                viewModel.router.navigate(to: "areas-kitchen")
                let sheet = await driver.waitUntil { driver.presented != nil }
                try #require(sheet)
                await driver.settle()
            }

            viewModel.router.openPage("/config/automation/edit/new")
            let covered = await driver.waitUntil { driver.isCovered }
            #expect(covered)
            #expect(driver.depth == 1)

            viewModel.router.navigate(to: "areas-kitchen")
            let pushed = await driver.waitUntil { driver.depth == 2 }
            #expect(pushed)
            #expect(viewModel.router.editorPath == ["areas-kitchen"])

            let cover = driver.presented
            viewModel.showSearch()
            let search = await driver.waitUntil { driver.presented !== cover }
            #expect(search)
            #expect(viewModel.router.editor != nil)
            viewModel.router.isShowingSearch = false
            let back = await driver.waitUntil { driver.presented === cover }
            #expect(back)

            viewModel.router.editor = nil
            let closed = await driver.waitUntil {
                !driver.isCovered && (driver.presented != nil) == isOverASheet
            }
            #expect(closed)
            #expect((viewModel.router.areaSheet != nil) == isOverASheet)
        }
    }

    /// A copy of an automation opens in the editor with what was copied.
    @Test func anAutomationsEditorStartsWithACopy() async throws {
        try await withPage(address: "/home") { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)

            viewModel.router.openEditor(
                .automationEditor(id: nil),
                initialConfig: .object(["alias": "Copied lights", "triggers": .array([]), "actions": .array([])])
            )

            let covered = await driver.waitUntil { driver.isCovered }
            #expect(covered)
            let isShown = await isLabelled("Copied lights", in: driver)
            #expect(isShown)
        }
    }

    /// "Edit" in an automation's details closes them for its editor.
    @Test func anAutomationsEditorTakesThePlaceOfItsDetails() async throws {
        try await withPage(address: "/home") { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            viewModel.router.moreInfo = DashboardMoreInfoTarget(entityId: "automation.morning", sourceID: nil)
            let details = await driver.waitUntil { driver.presented != nil }
            try #require(details)
            await driver.settle()

            viewModel.router.navigate(to: "/config/automation/edit/1")

            let covered = await driver.waitUntil { driver.isCovered }
            #expect(covered)
            #expect(viewModel.router.moreInfo == nil)
        }
    }

    @Test func anEntitysDetailsAndACameraArePresented() async throws {
        try await withPage(address: "/home") { stub, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            stub.sendStates()
            let states = await driver.waitUntil { viewModel.context.states.all.count == 3 }
            try #require(states)

            viewModel.router.presentMoreInfo(entityId: "light.kitchen")
            let details = await driver.waitUntil { driver.presented != nil }
            #expect(details)
            // What the details ask for and cannot have is said over them.
            viewModel.router.present(unsupported: "Nothing here")
            let said = await driver.waitUntil { driver.alert != nil }
            #expect(said)
            await driver.tapAlertButton()
            viewModel.router.moreInfo = nil
            let closed = await driver.waitUntil { driver.presented == nil }
            #expect(closed)

            viewModel.router.presentCamera(entityId: "camera.door")
            let camera = await driver.waitUntil { driver.presented != nil }
            #expect(camera)
            viewModel.router.camera = nil
            let cameraClosed = await driver.waitUntil { driver.presented == nil }
            #expect(cameraClosed)
        }
    }

    @Test func anActionThatAsksIsConfirmedBeforeItRuns() async throws {
        try await withPage(address: "/home") { stub, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            stub.sendStates()
            _ = await driver.waitUntil { viewModel.context.states.all.count == 3 }
            let sent = stub.connection.sent.count

            viewModel.router.confirmation = DashboardConfirmationRequest(
                action: .performAction(HADashboardServiceCall(
                    domain: "light",
                    service: "turn_off",
                    target: ["entity_id": "light.kitchen"]
                )),
                entityId: "light.kitchen",
                confirmation: HADashboardActionConfirmation(
                    text: "Turn it off?",
                    title: "Kitchen",
                    confirmText: "Yes",
                    dismissText: "No",
                    exemptedUserIds: []
                )
            )
            let asked = await driver.waitUntil { driver.alert != nil }
            try #require(asked)
            #expect(driver.alert?.title == "Kitchen")
            await driver.tapAlertButton("Yes")
            let ran = await driver.waitUntil { stub.connection.sent.count > sent }
            #expect(ran)
            let cleared = await driver.waitUntil { viewModel.router.confirmation == nil }
            #expect(cleared)
        }
    }

    @Test func theConfigurationSheetChangesHowViewsArePicked() async throws {
        try await withPickerStyle(.titleMenu) {
            try await withPage(address: "/home") { _, viewModel, driver, _ in
                let drawn = await driver.waitUntil { viewModel.rootView != nil }
                try #require(drawn)

                NativeHomeConfiguration.shared.isPresented = true
                let presented = await driver.waitUntil { driver.presented != nil }
                try #require(presented)
                let stylePicked = await driver.tapButton(titled: NativeHomeViewPickerStyle.bottomMenu.title)
                #expect(stylePicked)
                let changed = await driver.waitUntil {
                    NativeHomeConfiguration.shared.viewPickerStyle == .bottomMenu
                }
                #expect(changed)
                NativeHomeConfiguration.shared.isPresented = false
                let closed = await driver.waitUntil { driver.presented == nil }
                #expect(closed)
            }
        }
    }

    // MARK: - The editors around the home

    @Test func theHomesEditorSavesAndLeadsToTheAreas() async throws {
        try await withPage(address: "/home") { stub, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)

            viewModel.router.isEditingHome = true
            let summary = FrontendStrings.uiPanelLovelaceStrategyLightLights
            try await #require(isLabelled(summary, in: driver))
            await #expect(driver.tapButton(titled: summary))
            await #expect(driver.tapButton(titled: L10n.saveLabel))
            let saved = await driver.waitUntil { stub.connection.sentCommands.contains("frontend/set_system_data") }
            #expect(saved)
            let closed = await driver.waitUntil { !viewModel.router.isEditingHome && driver.presented == nil }
            #expect(closed)
            if #available(iOS 18, *) {
                ToastPresenter.shared.hideCurrent()
            }

            viewModel.router.isEditingHome = true
            let areas = FrontendStrings.format(
                FrontendStrings.uiPanelHomeEditorAreasHint,
                ["areas_page": FrontendStrings.uiPanelHomeEditorAreasPage]
            )
            try await #require(isLabelled(areas, in: driver))
            await #expect(driver.tapButton(titled: areas))
            let pushed = await driver.waitUntil {
                viewModel.router.path == [NativeSettingsPage.registries(.areas).route]
            }
            #expect(pushed)
        }
    }

    @Test func theProfileIsASheetOverThePage() async throws {
        try await withPage(address: "/home") { _, viewModel, driver, address in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)

            viewModel.router.isShowingProfile = true
            try await #require(isLabelled(L10n.NativeHome.Profile.serverSettings, in: driver))
            let bar = driver.navigationController?.topViewController?.navigationItem
            #expect(bar?.title == "Ann")
            // The way out is all the bar has: the page's menu stays with the page.
            #expect(bar?.leadingItemGroups.flatMap(\.barButtonItems).count == 1)
            #expect(bar?.trailingItemGroups.flatMap(\.barButtonItems).isEmpty == true)
            #expect(address.value == "/home")

            await driver.tapBarButton()
            let closed = await driver.waitUntil { !viewModel.router.isShowingProfile && driver.presented == nil }
            #expect(closed)
        }
    }

    @Test func theSecurityEditorIsPresented() async throws {
        try await withPage(address: "/home") { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)

            viewModel.router.isEditingSecurity = true
            let presented = await driver.waitUntil { driver.presented != nil }
            #expect(presented)
        }
    }

    @Test func anAreaDeletedFromItsEditorTakesItsPageAlong() async throws {
        try await withPage(address: "/home") { stub, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            viewModel.router.path = ["areas-kitchen"]

            viewModel.router.editedArea = NativeHomeEditedArea(id: "kitchen")
            try await #require(isLabelled(FrontendStrings.uiCommonDelete, in: driver))
            await #expect(driver.tapButton(titled: FrontendStrings.uiCommonDelete))
            let asked = await driver.waitUntil { driver.alert != nil }
            try #require(asked)
            await driver.tapAlertButton(FrontendStrings.uiCommonDelete)

            let deleted = await driver.waitUntil {
                stub.connection.sentCommands.contains("config/area_registry/delete")
            }
            #expect(deleted)
            let left = await driver.waitUntil { viewModel.router.path.isEmpty }
            #expect(left)
        }
    }

    /// An area's page in a sheet has the area's editor at the end of its bar and the way out at its start.
    @Test func anAreasSheetOpensTheAreasEditor() async throws {
        try await withPage(address: "/home") { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            let title = try #require(viewModel.editTitle(forViewPath: "areas-kitchen"))

            viewModel.router.navigate(to: "areas-kitchen")
            // Until the sheet has a bar, the buttons are those of the page under it.
            let hasTheEditor = await driver.waitUntil {
                driver.presented != nil && driver.barButtons.contains {
                    $0.title == title || $0.accessibilityLabel == title
                }
            }
            try #require(hasTheEditor)
            let bar = driver.navigationController?.topViewController?.navigationItem
            #expect(bar?.leadingItemGroups.flatMap(\.barButtonItems).count == 1)
            #expect(bar?.trailingItemGroups.flatMap(\.barButtonItems).count == 1)
            // A large title would push the way out to the other end of the bar.
            #expect(bar?.largeTitleDisplayMode == .never)
            await #expect(driver.tapBarButton(titled: title))

            let opened = await driver.waitUntil { viewModel.router.editedArea?.id == "kitchen" }
            #expect(opened)
        }
    }

    /// Whoever had the overview before it was the home is told, with a way to their dashboards.
    @Test func theNewOverviewsNoticeLeadsToTheDashboards() async throws {
        try await withPage(address: "/home", configure: { stub in
            stub.replies["frontend/get_system_data"] = HAData(value: ["value": [String: Any]()])
            stub.replies["get_panels"] = HAData(value: [
                "lovelace": ["component_name": "lovelace", "url_path": "lovelace", "title": "Overview"],
            ])
        }) { _, viewModel, driver, _ in
            let learnMore = FrontendStrings.uiPanelHomeBannerLearnMore
            try await #require(isLabelled(learnMore, in: driver))
            await #expect(driver.tapButton(titled: learnMore))

            let dashboards = FrontendStrings.format(
                FrontendStrings.uiPanelHomeNewOverviewDialogExistingDashboardsDescription,
                ["dashboard_settings": FrontendStrings.uiPanelHomeNewOverviewDialogDashboardSettings]
            )
            try await #require(isLabelled(dashboards, in: driver))
            await #expect(driver.tapButton(titled: dashboards))
            let pushed = await driver.waitUntil {
                viewModel.router.path == [NativeSettingsPage.dashboards(.dashboards).route]
            }
            #expect(pushed)
        }
    }

    // MARK: - The user's own dashboards

    @Test(arguments: NativeHomeViewPickerStyle.allCases)
    func aUsersDashboardIsDrawnWithItsViewsToPickFrom(style: NativeHomeViewPickerStyle) async throws {
        try await withPickerStyle(style) {
            try await withPage(address: "/rooms", preloading: ["rooms"]) { _, viewModel, driver, address in
                let drawn = await driver.waitUntil { viewModel.isDashboardLoaded(urlPath: "rooms") }
                try #require(drawn)
                await driver.settle()

                switch style {
                case .titleMenu, .bottomMenu:
                    let titles = await menuItemTitles(in: driver)
                    #expect(titles.contains("Second"))
                    #expect(!titles.contains("Hidden"))
                    let viewPicked = await selectMenuItem("Second", besides: "Main", in: driver)
                    #expect(viewPicked)
                case .topSegmented:
                    let segments = driver.views(of: UISegmentedControl.self)
                    #expect(segments.first?.numberOfSegments == 2)
                    await driver.selectSegment(1)
                case .bottomSegmented:
                    let viewTapped = await driver.tapButton(titled: "Second")
                    #expect(viewTapped)
                }
                let moved = await driver.waitUntil { address.value == "/rooms/second" }
                #expect(moved)
            }
        }
    }

    /// A swipe that ends on another view's page moves the app to it, and picking a view from the
    /// menu turns to its page.
    @Test func swipingADashboardGoesBetweenItsViews() async throws {
        try await withPickerStyle(.titleMenu) {
            try await withPage(address: "/rooms", preloading: ["rooms"]) { _, _, driver, address in
                await driver.settle()
                let pager = try #require(pager(in: driver))
                // The subview has no page.
                #expect(pager.numberOfItems(inSection: 0) == 2)

                await swipe(pager, toPage: 1, in: driver)
                let moved = await driver.waitUntil { address.value == "/rooms/second" }
                #expect(moved)

                let viewPicked = await selectMenuItem("Main", besides: "Second", in: driver)
                #expect(viewPicked)
                #expect(address.value == "/rooms/main")
                let turned = await driver.waitUntil { pager.contentOffset.x < 1 }
                #expect(turned)
            }
        }
    }

    /// A swipe on a pushed dashboard changes view in its place on the stack.
    @Test func swipingAPushedDashboardTakesItsPlace() async throws {
        try await withPage(address: "/home", preloading: ["rooms"]) { _, viewModel, driver, address in
            viewModel.router.path = [NativeHomePath.route(urlPath: "rooms", viewId: "main")]
            let pushed = await driver.waitUntil { driver.depth == 2 && pager(in: driver) != nil }
            try #require(pushed)
            await driver.settle()

            try await swipe(#require(pager(in: driver)), toPage: 1, in: driver)
            let moved = await driver.waitUntil {
                viewModel.router.path == [NativeHomePath.route(urlPath: "rooms", viewId: "second")]
            }
            #expect(moved)
            #expect(address.value == "/home")
        }
    }

    /// Cards of two views can go by the same name: what a tap presents grows out of the one on the
    /// page that is on screen.
    @Test func detailsGrowOutOfACardOfThePageOnScreen() async throws {
        try await withPage(address: "/rooms", preloading: ["rooms"]) { _, viewModel, driver, address in
            await driver.settle()
            let (level, sources) = try #require(viewModel.router.pageSources.first)
            let first = try #require(sources.current)
            #expect(first != level)
            #expect(viewModel.router.cardNamespace(in: level) == first)

            try await swipe(#require(pager(in: driver)), toPage: 1, in: driver)
            let moved = await driver.waitUntil { address.value == "/rooms/second" && sources.current != first }
            #expect(moved)
            #expect(viewModel.router.cardNamespace(in: level) == sources.current)

            viewModel.context.lastTapSource = "card"
            viewModel.router.presentMoreInfo(entityId: "light.kitchen")
            let shown = await driver.waitUntil { driver.presented != nil }
            #expect(shown)
            #expect(viewModel.router.moreInfo?.sourceID == "card")
            viewModel.router.moreInfo = nil
            let closed = await driver.waitUntil { driver.presented == nil }
            #expect(closed)

            viewModel.context.lastTapSource = "card"
            viewModel.router.presentCamera(entityId: "camera.door")
            let cameraShown = await driver.waitUntil { driver.presented != nil }
            #expect(cameraShown)
        }
    }

    /// Switched off in the experiment's configuration, a dashboard is one view at a time.
    @Test func aDashboardDoesNotSwipeWhenThatIsSwitchedOff() async throws {
        let configuration = NativeHomeConfiguration.shared
        let previous = configuration.swipesBetweenViews
        configuration.swipesBetweenViews = false
        defer { configuration.swipesBetweenViews = previous }
        try await withPage(address: "/rooms", preloading: ["rooms"]) { _, viewModel, driver, _ in
            await driver.settle()
            #expect(viewModel.isDashboardLoaded(urlPath: "rooms"))
            #expect(pager(in: driver) == nil)
        }
    }

    /// There is nothing to swipe to from a subview, nor in a dashboard with one view the app draws.
    @Test(arguments: ["/rooms/hidden", "/rooms/main"])
    func aViewWithNoneBesideItDoesNotSwipe(address: String) async throws {
        try await withPage(address: address, preloading: ["rooms"], configure: { stub in
            guard address == "/rooms/main" else {
                return
            }
            stub.dashboards["rooms"] = HAData(value: ["title": "Rooms", "views": [
                ["title": "Main", "path": "main", "cards": [["type": "markdown", "content": "Hello"]]],
                ["title": "Generated", "path": "generated", "strategy": ["type": "custom:made-up"]],
            ]])
        }) { _, viewModel, driver, _ in
            await driver.settle()
            #expect(viewModel.isDashboardLoaded(urlPath: "rooms"))
            #expect(pager(in: driver) == nil)
        }
    }

    @Test func aDashboardOpenedOnASubviewLeadsBackToTheViewItNames() async throws {
        try await withPage(address: "/rooms/hidden", preloading: ["rooms"]) { _, viewModel, driver, address in
            let drawn = await driver.waitUntil { viewModel.isDashboardLoaded(urlPath: "rooms") }
            try #require(drawn)
            await driver.settle()

            let wentBack = await driver.tapButton(titled: FrontendStrings.uiCommonBack)
            #expect(wentBack)
            let moved = await driver.waitUntil { address.value == "/rooms/main" }
            #expect(moved)
        }
    }

    @Test func pullingADashboardDownReadsItAgain() async throws {
        try await withPage(address: "/rooms", preloading: ["rooms"]) { stub, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.isDashboardLoaded(urlPath: "rooms") }
            try #require(drawn)
            await driver.settle()
            let reads = stub.connection.sentCommands.filter { $0 == "lovelace/config" }.count

            let pulled = await refresh(driver)
            #expect(pulled)
            let readAgain = await driver.waitUntil {
                stub.connection.sentCommands.filter { $0 == "lovelace/config" }.count > reads
            }
            #expect(readAgain)
        }
    }

    @Test func aScreenOfADashboardNotReadYetIsReadWhenPushed() async throws {
        try await withPage(address: "/rooms", preloading: ["rooms"]) { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.isDashboardLoaded(urlPath: "rooms") }
            try #require(drawn)

            viewModel.router.path.append("/strategic/0")
            let read = await driver.waitUntil { viewModel.answeredDashboards.contains("strategic") }
            #expect(read)
            viewModel.router.path = ["areas-kitchen"]
            let pushed = await driver.waitUntil { driver.depth == 2 }
            #expect(pushed)
        }
    }

    /// A pushed dashboard changes view in its place on the stack, and the page under it stays.
    @Test func anotherViewOfAPushedDashboardTakesItsPlace() async throws {
        try await withPickerStyle(.titleMenu) {
            try await withPage(address: "/home", preloading: ["rooms"]) { _, viewModel, driver, address in
                viewModel.router.path = [NativeHomePath.route(urlPath: "rooms", viewId: "main")]
                let pushed = await driver.waitUntil { driver.depth == 2 }
                try #require(pushed)
                await driver.settle()

                let viewPicked = await selectMenuItem("Second", besides: "Main", in: driver)
                #expect(viewPicked)

                #expect(viewModel.router.path == [NativeHomePath.route(urlPath: "rooms", viewId: "second")])
                #expect(address.value == "/home")
            }
        }
    }

    /// A screen pushed by an address that names no view, or one that is gone, shows the first, and
    /// changes view like any other.
    @Test(arguments: ["gone", nil])
    func aPushedDashboardChangesViewWhateverItsAddress(viewPath: String?) async throws {
        try await withPickerStyle(.titleMenu) {
            try await withPage(address: "/home", preloading: ["rooms"]) { _, viewModel, driver, _ in
                viewModel.router.path = [NativeHomePath.route(urlPath: "rooms", viewId: viewPath)]
                let pushed = await driver.waitUntil { driver.depth == 2 }
                try #require(pushed)
                await driver.settle()

                let viewPicked = await selectMenuItem("Second", besides: "Main", in: driver)
                #expect(viewPicked)

                #expect(viewModel.router.path == [NativeHomePath.route(urlPath: "rooms", viewId: "second")])
            }
        }
    }

    /// The page the app is on when the view it is of is deleted shows the first, not that it has
    /// no native version.
    @Test func aPageOnAViewThatIsGoneShowsTheFirst() async throws {
        try await withPickerStyle(.titleMenu) {
            try await withPage(address: "/rooms/gone", preloading: ["rooms"]) { _, _, driver, address in
                await driver.settle()
                let labels = await driver.accessibilityLabels()
                #expect(!labels.contains { $0.contains(L10n.NativeHome.Unavailable.Page.strategyDashboard) })

                let viewPicked = await selectMenuItem("Second", besides: "Main", in: driver)
                #expect(viewPicked)
                #expect(address.value == "/rooms/second")
            }
        }
    }

    /// A dashboard with no views says so, with the editor that gives it one: as the page the app is
    /// on, and pushed over another.
    @Test(arguments: [true, false])
    func aDashboardWithNoViewsCanBeEdited(isRoot: Bool) async throws {
        try await withPage(
            address: isRoot ? "/rooms" : "/home",
            preloading: ["rooms"],
            isWide: true,
            configure: { $0.dashboards["rooms"] = HAData(value: ["title": "Rooms", "views": [[String: Any]]()]) }
        ) { _, viewModel, driver, _ in
            if !isRoot {
                viewModel.router.path = [NativeHomePath.route(urlPath: "rooms", viewId: nil)]
                let pushed = await driver.waitUntil { driver.depth == 2 }
                try #require(pushed)
            }
            let isSaid = await isLabelled(FrontendStrings.uiPanelLovelaceEditorSelectViewNoViews, in: driver)
            #expect(isSaid)

            let editPicked = await pickBarAction(FrontendStrings.uiPanelLovelaceMenuConfigureUi, in: driver)
            #expect(editPicked)
            #expect(viewModel.router.editedDashboard?.urlPath == "rooms")
        }
    }

    @Test func theDashboardsEditorClosesOntoWhatIsStored() async throws {
        try await withPage(address: "/rooms", preloading: ["rooms"]) { stub, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.isDashboardLoaded(urlPath: "rooms") }
            try #require(drawn)

            viewModel.edit(urlPath: "rooms", viewId: "main", viewPath: "main")
            let hasDone = await driver.waitUntil {
                driver.presented != nil && driver.barButtons.contains {
                    $0.title == L10n.doneLabel || $0.accessibilityLabel == L10n.doneLabel
                }
            }
            try #require(hasDone)
            await driver.settle()
            let reads = stub.connection.sentCommands.filter { $0 == "lovelace/config" }.count
            await #expect(driver.tapBarButton(titled: L10n.doneLabel))

            let closed = await driver.waitUntil {
                viewModel.router.editedDashboard == nil && driver.presented == nil
            }
            #expect(closed)
            let readAgain = await driver.waitUntil {
                stub.connection.sentCommands.filter { $0 == "lovelace/config" }.count > reads
            }
            #expect(readAgain)
        }
    }

    /// The home, the user's dashboards and the energy page add to Home Assistant, as in the
    /// frontend; the other pages do not.
    @Test(arguments: [("/home", true), ("/rooms", true), ("/energy", true), ("/history", false)])
    func thePagesThatAddToHomeAssistantAreTheFrontends(address: String, adds: Bool) async throws {
        try await withPage(address: address, preloading: ["rooms"], isWide: true) { _, viewModel, driver, _ in
            let isRead = await driver.waitUntil { viewModel.canAdd && viewModel.hasAssist }
            try #require(isRead)
            var titles: [String] = []
            for _ in 0 ..< 100 where !titles.contains(FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist) {
                titles = await barActionTitles(in: driver)
            }
            try #require(titles.contains(FrontendStrings.uiPanelLovelaceEditorActionEditorActionsAssist))

            // A button of its own, or among the items of the bar's one menu.
            let offersAdding = titles.contains(FrontendStrings.uiPanelLovelaceMenuAdd)
                || titles.contains(FrontendStrings.uiPanelLovelaceMenuCreateArea)
            #expect(offersAdding == adds)
        }
    }

    // MARK: - Pages with no native version

    @Test func aDashboardGeneratedByAStrategyIsSaidToHaveNoNativeVersion() async throws {
        try await withPage(address: "/strategic") { _, viewModel, driver, _ in
            let answered = await driver.waitUntil { viewModel.answeredDashboards.contains("strategic") }
            try #require(answered)
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains { $0.contains(L10n.NativeHome.Unavailable.Page.strategyDashboard) })
        }
    }

    @Test func aPageWithNoNativeVersionIsSaidOnceThePagesAreKnown() async throws {
        try await withPage(address: "/hacs", installsAPI: false) { stub, viewModel, driver, _ in
            #expect(!viewModel.knowsThePages)
            #expect(driver.views(of: UIActivityIndicatorView.self).isEmpty == false)

            stub.installAPI()
            let known = await driver.waitUntil(timeout: 15) { viewModel.knowsThePages }
            try #require(known)
            let said = await driver.waitUntil {
                driver.views(of: UIActivityIndicatorView.self).isEmpty
            }
            #expect(said)
            let labels = await driver.accessibilityLabels()
            #expect(labels.contains { $0.contains(L10n.NativeHome.Unavailable.Page.message) })
        }
    }

    @Test func aLinkTheAppOpensClearsWhatIsOverThePages() async throws {
        try await withPage(address: "/home") { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            viewModel.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)
            let sheet = await driver.waitUntil { driver.presented != nil }
            try #require(sheet)

            AppPresentationDismisser.shared.dismissAll()
            let cleared = await driver.waitUntil { viewModel.router.areaSheet == nil && driver.presented == nil }
            #expect(cleared)
        }
    }

    /// A page shown over the tabs presents what its taps ask for, and the tabs under it do not.
    @Test func aCoverPresentsForItselfAndTheTabsUnderItDoNot() async throws {
        try await withPage(address: "/home") { _, viewModel, driver, _ in
            let drawn = await driver.waitUntil { viewModel.rootView != nil }
            try #require(drawn)
            let cover = await SwiftUIScreenDriver.show(
                NavigationStack { Text(verbatim: "Cover") }
                    .modifier(NativeHomeChrome(viewModel: viewModel, level: .cover)),
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
            defer {
                cover.host.dismiss(animated: false)
                cover.close()
            }
            let covered = await SwiftUIScreenDriver.show(
                Text(verbatim: "Tabs").modifier(NativeHomeChrome(viewModel: viewModel, level: .tabs(isCovered: true))),
                size: CGSize(width: 390, height: 844),
                inNavigationStack: false
            )
            defer { covered.close() }

            viewModel.router.present(unsupported: "Over the cover")
            let onCover = await cover.waitUntil { cover.alert != nil }
            #expect(onCover)
            #expect(covered.alert == nil)
            viewModel.router.unsupportedAction = nil
        }
    }

    // MARK: - The theme

    @Test func theServersThemeIsAppliedAtTheRootOnlyWhileTheNativeHomeIsOn() async throws {
        try await withPage(address: "/home") { _, viewModel, _, _ in
            let themed = await SwiftUIScreenDriver.show(
                Text(verbatim: "Themed").nativeHomeTheme(viewModel),
                inNavigationStack: false
            )
            defer { themed.close() }
            let plain = await SwiftUIScreenDriver.show(
                Text(verbatim: "Plain").nativeHomeTheme(nil),
                inNavigationStack: false
            )
            defer { plain.close() }
            let themedLabels = await themed.accessibilityLabels()
            let plainLabels = await plain.accessibilityLabels()
            #expect(themedLabels.contains("Themed"))
            #expect(plainLabels.contains("Plain"))
        }
    }

    // MARK: - Helpers

    /// The page the tab bar shows, which it moves when the router asks.
    private final class Address: ObservableObject {
        @Published var value: String?

        init(_ value: String?) {
            self.value = value
        }
    }

    /// A page as the tab bar hosts it: under the chrome and theme of the native home.
    private struct Harness: View {
        @ObservedObject var address: Address
        let viewModel: NativeHomeViewModel

        var body: some View {
            NativeHomePage(viewModel: viewModel, address: address.value, title: "Page") {
                ToolbarItem(placement: .topBarTrailing) {
                    Text(verbatim: "Bar")
                }
            }
            .modifier(NativeHomeChrome(viewModel: viewModel))
        }
    }

    private func withPage(
        address initial: String?,
        installsAPI: Bool = true,
        failing: Set<String> = [],
        preloading dashboards: [String] = [],
        isWide: Bool = false,
        configure: (NativeHomeServerStub) -> Void = { _ in },
        _ body: (NativeHomeServerStub, NativeHomeViewModel, SwiftUIScreenDriver, Address) async throws -> Void
    ) async throws {
        let previousIcons = Current.entityComponentIcons
        Current.entityComponentIcons = { NativeHomeIconsStub() }
        defer { Current.entityComponentIcons = previousIcons }
        let stub = NativeHomeServerStub(installsAPI: installsAPI)
        stub.failing = failing
        configure(stub)
        let viewModel = NativeHomeViewModel(server: stub.server)
        let address = Address(initial)
        viewModel.router.onMove = { [weak viewModel] moved in
            address.value = moved
            viewModel?.router.didMove(to: moved)
        }
        viewModel.router.didMove(to: initial)
        // A stack that replaces another in a window of a test's own (the spinner a page shows
        // while its dashboard is read) comes up without its bar: the dashboards are read first.
        if !dashboards.isEmpty {
            await viewModel.start()
            for urlPath in dashboards {
                await viewModel.loadDashboard(urlPath: urlPath)
            }
        }
        let driver = await SwiftUIScreenDriver.show(
            Harness(address: address, viewModel: viewModel),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        // On a wide screen everything the bar offers is a button of its own, which a test can read:
        // the system fills its overflow menu only as it opens.
        if isWide, #available(iOS 17.0, *) {
            driver.host.traitOverrides.horizontalSizeClass = .regular
            await driver.settle()
        }
        defer {
            viewModel.router.dismissAll()
            driver.host.dismiss(animated: false)
            driver.close()
            viewModel.stop()
            NativeHomeCache.remove(serverId: stub.server.identifier.rawValue)
        }
        try await body(stub, viewModel, driver, address)
    }

    /// Waits for something called `label` to be on screen, sheets included.
    ///
    /// The driver's window has no scene, so a sheet whose content changes once it is up is not
    /// always drawn again by itself: everything in it is laid out on each try.
    private func isLabelled(_ label: String, in driver: SwiftUIScreenDriver) async -> Bool {
        for _ in 0 ..< 50 {
            if let sheet = driver.presented?.view {
                for view in driver.views(of: UIView.self, in: sheet) {
                    view.setNeedsLayout()
                }
            }
            if await driver.accessibilityLabels().contains(label) {
                return true
            }
            try? await Task.sleep(for: .milliseconds(100))
        }
        await print("Not on screen: \(label), only \(driver.accessibilityLabels())")
        return false
    }

    /// What the pages of a dashboard's views are swiped in, where there are several.
    private func pager(in driver: SwiftUIScreenDriver) -> UICollectionView? {
        driver.views(of: UICollectionView.self).first(where: \.isPagingEnabled)
    }

    /// Leaves the pager on a page, as a finger does.
    private func swipe(_ pager: UICollectionView, toPage page: Int, in driver: SwiftUIScreenDriver) async {
        pager.delegate?.scrollViewWillBeginDragging?(pager)
        pager.contentOffset.x = pager.bounds.width * CGFloat(page)
        pager.delegate?.scrollViewDidEndDragging?(pager, willDecelerate: false)
        pager.delegate?.scrollViewDidEndDecelerating?(pager)
        await driver.settle()
    }

    private func withPickerStyle(_ style: NativeHomeViewPickerStyle, _ body: () async throws -> Void) async throws {
        let configuration = NativeHomeConfiguration.shared
        let previous = configuration.viewPickerStyle
        configuration.viewPickerStyle = style
        defer { configuration.viewPickerStyle = previous }
        try await body()
    }

    private func withDisconnectedStyle(
        _ style: NativeHomeDisconnectedStyle,
        _ body: () async throws -> Void
    ) async throws {
        let configuration = NativeHomeConfiguration.shared
        let previous = configuration.disconnectedStyle
        configuration.disconnectedStyle = style
        defer { configuration.disconnectedStyle = previous }
        try await body()
    }

    /// The SwiftUI menus anywhere in the window, the bar's included, their items loaded the way
    /// opening them loads them.
    private func menuButtons(in driver: SwiftUIScreenDriver) async -> [UIButton] {
        let buttons = driver.views(of: UIButton.self).filter { $0.menu != nil }
        for button in buttons {
            button.sendActions(for: .menuActionTriggered)
        }
        await driver.settle(1)
        return buttons
    }

    private func menuActions(in menu: UIMenu?) -> [UIAction] {
        (menu?.children ?? []).flatMap { element -> [UIAction] in
            if let action = element as? UIAction {
                return [action]
            }
            if let submenu = element as? UIMenu {
                return menuActions(in: submenu)
            }
            return []
        }
    }

    /// What the bar of the screen on top offers by name: its buttons where each action is one,
    /// and what its menus hold.
    private func barActionTitles(in driver: SwiftUIScreenDriver) async -> [String] {
        let buttons = driver.barButtons.compactMap { $0.title ?? $0.accessibilityLabel }
        return await buttons + menuItemTitles(in: driver)
    }

    /// Taps the bar's button called `title`, or picks it from the bar's menu where the actions
    /// are in one.
    private func pickBarAction(_ title: String, in driver: SwiftUIScreenDriver) async -> Bool {
        if driver.barButtons.contains(where: { $0.title == title || $0.accessibilityLabel == title }) {
            return await driver.tapBarButton(titled: title)
        }
        return await selectMenuItem(title, in: driver)
    }

    private func menuItemTitles(in driver: SwiftUIScreenDriver) async -> [String] {
        await menuButtons(in: driver).flatMap { menuActions(in: $0.menu) }.map(\.title)
    }

    /// Picks the item titled `title` from the menus in the window; with `sibling`, only from a menu
    /// that also offers an item titled `sibling`.
    private func selectMenuItem(_ title: String, besides sibling: String? = nil, in driver: SwiftUIScreenDriver) async
        -> Bool {
        for button in await menuButtons(in: driver) {
            let actions = menuActions(in: button.menu)
            if let sibling, !actions.contains(where: { $0.title == sibling }) {
                continue
            }
            if let action = actions.first(where: { $0.title == title }) {
                action.perform(NSSelectorFromString("performWithSender:target:"), with: button, with: nil)
                await driver.settle()
                return true
            }
        }
        return false
    }

    /// Pulls the scroll view on top down, firing its `.refreshable` action.
    private func refresh(_ driver: SwiftUIScreenDriver) async -> Bool {
        var control: UIRefreshControl?
        _ = await driver.waitUntil {
            control = driver.views(of: UIScrollView.self, in: driver.topView).compactMap(\.refreshControl).first
            return control != nil
        }
        guard let control else {
            return false
        }
        control.beginRefreshing()
        control.sendActions(for: .valueChanged)
        await driver.settle()
        return true
    }
}
