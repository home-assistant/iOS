import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// The router has no web frontend to fall back on: it moves between the pages the app draws, and
/// says what was asked for when that has no native version yet.
@MainActor
struct NativeHomeRouterTests {
    private struct Fixture {
        let router: NativeHomeRouter
        let dataSource: NativeHomeRouterDataSourceStub
        let context: DashboardContext
        /// The pages the router asked its host to move to.
        let moves: () -> [String]
    }

    private func makeFixture(address: String? = "/home") -> Fixture {
        let context = DashboardContext()
        let router = NativeHomeRouter(context: context)
        let dataSource = NativeHomeRouterDataSourceStub()
        router.dataSource = dataSource
        var moves: [String] = []
        router.onMove = { [weak router] address in
            moves.append(address)
            router?.didMove(to: address)
        }
        router.didMove(to: address)
        return Fixture(router: router, dataSource: dataSource, context: context, moves: { moves })
    }

    /// What the router does after an `await` of its own is done a turn or two later.
    private func settle() async {
        for _ in 0 ..< 5 {
            await Task.yield()
            try? await Task.sleep(for: .milliseconds(5))
        }
    }

    // MARK: - Taps

    @Test func aPageWithNoNativeVersionIsSaidAndNothingElseHappens() {
        let fixture = makeFixture()

        fixture.router.openPage("/hacs?search=motion")

        #expect(fixture.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/hacs"))
        #expect(fixture.moves().isEmpty)
        #expect(fixture.router.path.isEmpty)
    }

    @Test func aPageOfTheSettingsTheAppDrawsIsPushedForAnAdministrator() {
        let fixture = makeFixture()

        fixture.router.openPage("/config/updates?historyBack=1")

        #expect(fixture.router.path == [NativeConfigPage.updates.route])
        #expect(NativeConfigPage(route: fixture.router.path[0]) == .updates)
        #expect(fixture.router.unsupportedAction == nil)
        #expect(fixture.moves().isEmpty)
    }

    @Test func aPageAboutOneOfTheRegistriesIsPushedWithWhatItIsAbout() {
        let fixture = makeFixture()

        fixture.router.openPage("/config/devices/device/abc123")
        fixture.router.openPage("/config/integrations/integration/hue")

        #expect(fixture.router.path == [
            "registries:/config/devices/device/abc123",
            "registries:/config/integrations/integration/hue",
        ])
        #expect(NativeSettingsPage(route: fixture.router.path[0]) == .registries(.device(deviceId: "abc123")))
        #expect(fixture.router.unsupportedAction == nil)
        #expect(fixture.moves().isEmpty)
    }

    @Test func aPageOfTheSettingsIsNeitherAViewOfTheHomeNorTakenAwayWhenTheHomeChanges() {
        let fixture = makeFixture()
        fixture.router.navigate(to: "lights")
        fixture.router.openPage("/config/areas")

        #expect(fixture.router.currentViewPath == "lights")

        fixture.router.dashboardDidChange()

        #expect(fixture.router.path == ["lights", NativeSettingsPage.registries(.areas).route])
    }

    @Test func aPageOfTheSettingsIsNotForSomeoneWhoIsNotAnAdministrator() {
        let fixture = makeFixture()
        fixture.dataSource.isAdmin = false

        fixture.router.openPage("/config/updates")

        #expect(fixture.router.path.isEmpty)
        #expect(fixture.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/updates"))
    }

    /// At launch the user is not known yet: a link to the settings waits for them rather than
    /// being refused to an administrator.
    @Test func aLinkToTheSettingsBeforeTheUserIsKnownWaitsForThem() async {
        let fixture = makeFixture()
        fixture.dataSource.knowsThePages = false
        fixture.dataSource.isAdmin = false

        fixture.router.open(address: "/config/updates")
        await settle()
        #expect(fixture.router.path.isEmpty)
        #expect(fixture.router.unsupportedAction == nil)

        fixture.dataSource.isAdmin = true
        fixture.dataSource.knowsThePages = true
        fixture.router.dashboardDidChange()
        await settle()

        #expect(fixture.router.path == [NativeConfigPage.updates.route])
        #expect(fixture.router.unsupportedAction == nil)
    }

    @Test func aLinkToASettingsPageOpensTheEntityItNames() async {
        let fixture = makeFixture()
        var requests: [DashboardActionRequest] = []
        fixture.context.perform = { requests.append($0) }

        fixture.router.open(address: "/config/updates?more-info-entity-id=update.home_assistant_core")
        await settle()

        #expect(fixture.router.path == [NativeConfigPage.updates.route])
        #expect(requests == [.moreInfo(entityId: "update.home_assistant_core")])
    }

    @Test func aLinkToTheSettingsOpensTheEntityItNamesOnceTheyAreUp() async {
        let fixture = makeFixture()
        var requests: [DashboardActionRequest] = []
        var settingsOpened = 0
        fixture.context.perform = { requests.append($0) }
        fixture.router.onOpenSettings = { settingsOpened += 1 }

        fixture.router.open(address: "/config?more-info-entity-id=update.home_assistant_core")
        await settle()
        #expect(settingsOpened == 1)
        #expect(requests.isEmpty)

        fixture.router.isCoveredBySettings = true
        await settle()

        #expect(requests == [.moreInfo(entityId: "update.home_assistant_core")])
    }

    /// Energy draws its own stack, which shows nothing pushed on the router's: a settings page
    /// opened from it is a sheet over it.
    @Test func aSettingsPageFromAPageWithAStackOfItsOwnOpensInASheet() async {
        let fixture = makeFixture(address: "/energy")

        fixture.router.openPage("/config/updates")
        await settle()

        #expect(fixture.router.path.isEmpty)
        #expect(fixture.router.areaSheet?.route == NativeConfigPage.updates.route)

        // Inside the sheet, the next one is pushed there.
        fixture.router.openPage("/config/areas")
        #expect(fixture.router.sheetPath == [NativeSettingsPage.registries(.areas).route])
    }

    /// A web page shows the router's stack, as a dashboard does: a settings page opened over it is
    /// pushed there.
    @Test func aSettingsPageOverAWebPageIsPushed() async {
        let fixture = makeFixture(address: "/grafana")

        fixture.router.openPage("/config/updates")
        await settle()

        #expect(fixture.router.path == [NativeConfigPage.updates.route])
        #expect(fixture.router.areaSheet == nil)
    }

    /// On the More tab's list no page is on screen (a link closes the page that was over the
    /// list): a settings page a link leads to opens in a sheet over the list, where the stack of
    /// the page the app is on would not be seen until that page was opened again.
    @Test func aLinkToASettingsPageWhileNoPageIsOnScreenOpensInASheet() async {
        let fixture = makeFixture(address: "/home")
        var isOnScreen = false
        fixture.router.isPageOnScreen = { isOnScreen }

        fixture.router.open(address: "/config/areas")
        await settle()

        #expect(fixture.router.path.isEmpty)
        #expect(fixture.router.areaSheet?.route == NativeSettingsPage.registries(.areas).route)
        #expect(fixture.router.areaSheet?.sourceID == nil)
        #expect(fixture.moves().isEmpty)

        // What the sheet's page leads to is pushed inside the sheet.
        fixture.router.openPage("/config/updates")
        #expect(fixture.router.sheetPath == [NativeConfigPage.updates.route])
        #expect(fixture.router.path.isEmpty)

        // With the page back on screen, its stack is what shows a settings page again.
        fixture.router.areaSheet = nil
        isOnScreen = true
        fixture.router.open(address: "/config/areas")
        await settle()
        #expect(fixture.router.path == [NativeSettingsPage.registries(.areas).route])
        #expect(fixture.router.areaSheet == nil)
    }

    /// A tap on a row that leads to a settings page, from something shown over the More tab's
    /// list (the search), is no different from a link.
    @Test func aSettingsPageAskedForWhileNoPageIsOnScreenOpensInASheet() {
        let fixture = makeFixture(address: "/lovelace/rooms")
        fixture.router.isPageOnScreen = { false }

        fixture.router.openPage("/config/updates")

        #expect(fixture.router.path.isEmpty)
        #expect(fixture.router.areaSheet?.route == NativeConfigPage.updates.route)
    }

    @Test func aNavigateActionToAPageWithNoNativeVersionIsSaid() {
        let fixture = makeFixture()

        fixture.router.navigate(to: "/config")

        #expect(fixture.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config"))
        #expect(fixture.router.path.isEmpty)
    }

    @Test func aViewOfOneOfTheUsersDashboardsIsPushedOverThePage() async {
        let fixture = makeFixture()

        fixture.router.openPage("/lovelace/garden")
        await settle()

        #expect(fixture.router.path == ["/lovelace/garden"])
        #expect(fixture.router.unsupportedAction == nil)
    }

    /// A new dashboard has no views until its editor gives it one, which its page offers.
    @Test func aDashboardWithNoViewsYetIsOpenedLikeAnyOther() async {
        let fixture = makeFixture()
        fixture.dataSource.dashboards["new"] = []
        fixture.dataSource.emptyDashboards = ["new"]

        fixture.router.openPage("/new")
        await settle()
        #expect(fixture.router.path == ["/new"])

        fixture.router.open(address: "/new")
        await settle()
        #expect(fixture.moves() == ["/new"])
        #expect(fixture.router.unsupportedAction == nil)
    }

    @Test func aDashboardThatCannotBeDrawnIsSaid() async {
        let fixture = makeFixture()

        fixture.router.openPage("/generated")
        await settle()

        #expect(fixture.router.path.isEmpty)
        #expect(fixture.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/generated"))
    }

    @Test func aViewOfTheHomeDashboardIsPushedOrShownInASheet() async {
        let fixture = makeFixture()

        fixture.router.navigate(to: "lights")
        #expect(fixture.router.path == ["lights"])

        fixture.router.navigate(to: "areas-kitchen")
        await settle()
        #expect(fixture.router.areaSheet?.route == "areas-kitchen")
    }

    @Test func anAreaIsPushedFromASectionsHeadingAndShownInASheetFromItsCard() async {
        let fixture = makeFixture()
        fixture.router.navigate(to: "lights")

        fixture.router.navigate(to: "/home/areas-kitchen", from: .heading)
        await settle()
        #expect(fixture.router.path == ["lights", "areas-kitchen"])
        #expect(fixture.router.areaSheet == nil)

        // The heading of the area that is already on screen leads nowhere new.
        fixture.router.navigate(to: "/home/areas-kitchen", from: .heading)
        #expect(fixture.router.path == ["lights", "areas-kitchen"])

        fixture.router.popToRoot()
        fixture.router.navigate(to: "/home/areas-kitchen", from: .card)
        await settle()
        #expect(fixture.router.path.isEmpty)
        #expect(fixture.router.areaSheet?.route == "areas-kitchen")
    }

    @Test func anAreasCardOnOneOfTheUsersDashboardsOpensItsAreaInASheetToo() async {
        let fixture = makeFixture(address: "/lovelace/rooms")
        fixture.context.lastTapSource = "card/area-kitchen"

        fixture.router.navigate(to: "areas-kitchen", from: .card)
        await settle()

        #expect(fixture.router.areaSheet?.route == "areas-kitchen")
        // Out of the card that was tapped, which is what makes it grow out of it.
        #expect(fixture.router.areaSheet?.sourceID == "card/area-kitchen")
        #expect(fixture.router.path.isEmpty)

        // From a heading it is pushed, as on the home, and any other view of the home still is.
        fixture.router.areaSheet = nil
        fixture.router.navigate(to: "areas-kitchen", from: .heading)
        fixture.router.navigate(to: "lights")
        await settle()
        #expect(fixture.router.areaSheet == nil)
        #expect(fixture.router.path == ["areas-kitchen", "lights"])
    }

    @Test func anAreaFromAPageThatIsNotADashboardIsPushed() async {
        let fixture = makeFixture(address: "/energy")

        fixture.router.navigate(to: "areas-kitchen", from: .card)
        await settle()

        #expect(fixture.router.areaSheet == nil)
        #expect(fixture.router.path == ["areas-kitchen"])
    }

    @Test func theOverviewFromAnotherDashboardIsTheHomePage() {
        let fixture = makeFixture(address: "/lovelace/rooms")

        fixture.router.navigate(to: "/home")

        #expect(fixture.moves() == ["/home"])
    }

    @Test func aCameraOpensInThePlayerOutOfWhatWasTapped() async {
        let fixture = makeFixture()
        fixture.context.lastTapSource = "section/camera-card"

        fixture.router.presentCamera(entityId: "camera.door")
        await settle()

        #expect(fixture.router.camera?.entityId == "camera.door")
        #expect(fixture.router.camera?.sourceID == "section/camera-card")

        fixture.router.dismissAll()
        #expect(fixture.router.camera == nil)
    }

    @Test func somewhereElseTakesTheMapsOverviewDown() {
        let fixture = makeFixture()
        fixture.router.isShowingMapOverview = true

        fixture.router.dismissAll()

        #expect(!fixture.router.isShowingMapOverview)
    }

    /// From wherever it is opened, an automation's editor has the whole screen: neither the page's
    /// stack nor a sheet's holds it.
    @Test(arguments: [("/home", false), ("/home", true), ("/energy", false)])
    func anAutomationsEditorOpensOverTheWholeScreen(address: String, isInASheet: Bool) {
        let fixture = makeFixture(address: address)
        let sheet = isInASheet ? NativeHomeSheet(route: "areas-kitchen", sourceID: nil) : nil
        fixture.router.areaSheet = sheet
        fixture.router.moreInfo = DashboardMoreInfoTarget(entityId: "automation.morning", sourceID: nil)

        for page in ["automation", "script", "scene"] {
            fixture.router.editor = nil
            fixture.router.openPage("/config/\(page)/edit/1")

            #expect(fixture.router.editor?.route == "automations:/config/\(page)/edit/1")
            #expect(fixture.router.moreInfo == nil)
            #expect(fixture.router.path.isEmpty)
            #expect(fixture.router.sheetPath.isEmpty)
        }
        #expect(fixture.router.areaSheet == sheet)
        #expect(fixture.router.unsupportedAction == nil)
    }

    @Test func whatAnEditorLeadsToIsPushedInsideIt() async {
        let fixture = makeFixture()
        let traces = "/config/automation/trace/1?run_id=r1"
        fixture.router.areaSheet = NativeHomeSheet(route: "lights", sourceID: nil)
        fixture.router.openPage("/config/automation/edit/1")

        // The page already on top is not pushed again.
        fixture.router.openPage("/config/automation/edit/1")
        #expect(fixture.router.editorPath.isEmpty)

        fixture.router.openPage(traces)
        fixture.router.openPage(traces)
        fixture.router.navigate(to: "areas-kitchen")
        fixture.router.openPage("/lovelace/garden")
        await settle()
        #expect(fixture.router.editorPath == ["automations:" + traces, "areas-kitchen", "/lovelace/garden"])
        #expect(fixture.router.sheetPath.isEmpty)
        #expect(fixture.router.path.isEmpty)

        fixture.router.replaceView("garden", with: "terrace", ofDashboard: "lovelace")
        #expect(fixture.router.editorPath.last == "/lovelace/terrace")
        fixture.router.leaveArea("kitchen")
        #expect(fixture.router.editorPath == ["automations:" + traces, "/lovelace/terrace"])

        // The overview is what they are all over.
        fixture.router.navigate(to: NativeHomePath.overview)
        #expect(fixture.router.editor == nil)
        #expect(fixture.router.editorPath.isEmpty)
        #expect(fixture.router.areaSheet == nil)
    }

    /// A page with a stack of its own asks for the editor, which can start with a copy of another
    /// automation: something its address does not say.
    @Test func aPageOpensAnEditorWithWhatItStartsWith() {
        let fixture = makeFixture()
        let copy = HADashboardValue.object(["alias": "Copied lights"])
        fixture.router.moreInfo = DashboardMoreInfoTarget(entityId: "automation.morning", sourceID: nil)

        fixture.router.openEditor(.automationEditor(id: nil), initialConfig: copy)

        #expect(fixture.router.editor?.route == "automations:/config/automation/edit/new")
        #expect(fixture.router.editor?.initialConfig == copy)
        #expect(fixture.router.moreInfo == nil)
        #expect(fixture.router.path.isEmpty)

        fixture.router.openEditor(.sceneEditor(id: "1"))
        #expect(fixture.router.editor?.route == "automations:/config/scene/edit/1")
        #expect(fixture.router.editor?.initialConfig == nil)
    }

    /// An editor may hold changes that are not saved: only a move to another page takes it down.
    @Test func anEditorStaysUntilTheAppMovesToAnotherPage() {
        let fixture = makeFixture(address: nil)
        fixture.router.openPage("/config/automation/edit/1")

        fixture.router.didMove(to: "/home")
        #expect(fixture.router.editor != nil)
        fixture.router.didMove(to: "/home")
        #expect(fixture.router.editor != nil)

        fixture.router.didMove(to: "/energy")
        #expect(fixture.router.editor == nil)

        fixture.router.openPage("/config/automation/edit/1")
        fixture.router.dismissAll()
        #expect(fixture.router.editor == nil)
    }

    /// Something presented over the pages takes the sheet's place, but leaves the one an editor is
    /// over: the editor would go with it.
    @Test func theSheetUnderAnEditorStays() {
        let fixture = makeFixture()
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)
        fixture.router.openPage("/config/automation/edit/1")

        fixture.router.closeAreaSheet()
        #expect(fixture.router.areaSheet != nil)

        fixture.router.editor = nil
        fixture.router.closeAreaSheet()
        #expect(fixture.router.areaSheet == nil)
    }

    /// An area deleted on another device is noticed when the home is generated again.
    @Test func theSheetOfAnAreaAnotherDeviceDeletedCloses() {
        let fixture = makeFixture()
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)

        fixture.router.dashboardDidChange()
        #expect(fixture.router.areaSheet?.route == "areas-kitchen")

        fixture.dataSource.homeViews.remove("areas-kitchen")
        fixture.router.dashboardDidChange()
        #expect(fixture.router.areaSheet == nil)
    }

    @Test func theSheetOfAnAreaAnotherDeviceDeletedStaysUntilTheEditorOverItCloses() {
        let fixture = makeFixture()
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)
        fixture.router.openPage("/config/automation/edit/1")

        fixture.dataSource.homeViews.remove("areas-kitchen")
        fixture.router.dashboardDidChange()
        #expect(fixture.router.editor != nil)
        #expect(fixture.router.areaSheet?.route == "areas-kitchen")

        fixture.router.editor = nil
        #expect(fixture.router.areaSheet == nil)
    }

    /// An area deleted on another device leaves an open editor alone, and its sheet goes after it.
    @Test func theSheetOfADeletedAreaClosesAfterTheEditorOverIt() {
        let fixture = makeFixture()
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)
        fixture.router.openPage("/config/automation/edit/1")

        fixture.router.leaveArea("kitchen")
        #expect(fixture.router.editor != nil)
        #expect(fixture.router.areaSheet != nil)

        fixture.router.editor = nil
        #expect(fixture.router.areaSheet == nil)

        // The next sheet is another one, which stays.
        fixture.router.areaSheet = NativeHomeSheet(route: "lights", sourceID: nil)
        fixture.router.openPage("/config/automation/edit/1")
        fixture.router.editor = nil
        #expect(fixture.router.areaSheet != nil)
    }

    /// An editor left behind would come back over the page the screen is next opened on.
    @Test(arguments: [true, false])
    func somewhereElseTakesTheEditorsDown(byDismissing isDismissed: Bool) {
        let fixture = makeFixture()
        fixture.router.isEditingHome = true
        fixture.router.isEditingSecurity = true
        fixture.router.editedArea = NativeHomeEditedArea(id: "kitchen")
        fixture.router.editedDashboard = NativeHomeEditedDashboard(
            urlPath: "garden",
            viewIndex: 0,
            viewId: "0",
            viewPath: "0"
        )
        fixture.router.addition = .area
        fixture.router.isShowingProfile = true

        if isDismissed {
            fixture.router.dismissAll()
        } else {
            fixture.router.navigate(to: "lights")
        }

        #expect(!fixture.router.isEditingHome)
        #expect(!fixture.router.isEditingSecurity)
        #expect(fixture.router.editedArea == nil)
        #expect(fixture.router.editedDashboard == nil)
        #expect(fixture.router.addition == nil)
        #expect(!fixture.router.isShowingProfile)
    }

    // MARK: - A view shown in the place of another

    @Test func aPushedViewIsReplacedWhereItIs() {
        let fixture = makeFixture()
        fixture.router.path = ["areas-kitchen", "/garden/old", "/config/areas"]

        fixture.router.replaceView("old", with: "new", ofDashboard: "garden")

        #expect(fixture.router.path == ["areas-kitchen", "/garden/new", "/config/areas"])
        #expect(fixture.moves().isEmpty)
    }

    @Test func aViewPushedInASheetIsReplacedThere() {
        let fixture = makeFixture()
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)
        fixture.router.sheetPath = ["/garden/old"]

        fixture.router.replaceView("old", with: "new", ofDashboard: "garden")

        #expect(fixture.router.sheetPath == ["/garden/new"])
        #expect(fixture.moves().isEmpty)
    }

    @Test func aViewPushedByItsDashboardAloneIsReplaced() {
        let fixture = makeFixture()
        fixture.router.path = ["/garden", "/config/areas"]

        fixture.router.replaceView(nil, with: "new", ofDashboard: "garden")

        #expect(fixture.router.path == ["/garden/new", "/config/areas"])
    }

    // MARK: - What has no native version

    @Test func whatHasNoNativeVersionIsSaidByName() {
        let fixture = makeFixture()

        fixture.router.present(unavailable: "Search")

        #expect(fixture.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.feature("Search"))
    }

    @Test func everyFeatureWithNoNativeVersionHasAName() {
        for feature in DashboardUnavailableFeature.allCases {
            #expect(!feature.name.isEmpty)
        }
        let names = DashboardUnavailableFeature.allCases.map(\.name)
        #expect(Set(names).count == names.count)
    }

    // MARK: - From outside the dashboards

    @Test func aLinkToAPageTheAppDrawsMovesTheAppThere() async {
        let fixture = makeFixture()
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)
        fixture.router.isShowingNotifications = true

        fixture.router.open(address: "/lovelace/garden?edit=1")
        await settle()

        #expect(fixture.moves() == ["/lovelace/garden"])
        #expect(fixture.router.areaSheet == nil)
        #expect(!fixture.router.isShowingNotifications)
        #expect(fixture.router.unsupportedAction == nil)
    }

    @Test func aPageThatIsAWebPageIsMovedToRatherThanSaidToBeMissing() async {
        let fixture = makeFixture()
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)

        // A site in the sidebar, from a link and from a tap on a card.
        fixture.router.open(address: "/grafana")
        await settle()
        fixture.router.navigate(to: "/grafana")
        // An add-on's interface, named outright.
        fixture.router.navigate(to: "/hassio/ingress/core_ssh")

        #expect(fixture.moves() == ["/grafana", "/grafana", "/hassio/ingress/core_ssh"])
        #expect(fixture.router.areaSheet == nil)
        #expect(fixture.router.unsupportedAction == nil)
        #expect(fixture.router.path.isEmpty)
    }

    @Test func aLinkToTheHomeDashboardMovesTheAppThere() async {
        let fixture = makeFixture(address: "/lovelace")

        fixture.router.open(address: "/home/areas-kitchen")
        await settle()

        #expect(fixture.moves() == ["/home/areas-kitchen"])
    }

    @Test func aLinkToAPageWithNoNativeVersionIsSaidAndTheAppStaysWhereItIs() async {
        let fixture = makeFixture()

        fixture.router.open(address: "/hacs")
        await settle()

        #expect(fixture.moves().isEmpty)
        #expect(fixture.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/hacs"))
    }

    @Test func aRememberedPageIsShownAgainWhenTheAppDrawsItAndIsNotSaidWhenItDoesNot() async {
        let fixture = makeFixture()

        fixture.router.restore(address: "/hacs")
        fixture.router.restore(address: "/generated")
        await settle()

        #expect(fixture.moves().isEmpty)
        #expect(fixture.router.unsupportedAction == nil)

        fixture.router.restore(address: "/lovelace/garden")
        await settle()

        #expect(fixture.moves() == ["/lovelace/garden"])
        #expect(fixture.router.unsupportedAction == nil)
    }

    @Test func aLinkThatNamesAnEntityOpensItsDetailsOverThePage() async {
        let fixture = makeFixture()
        var requests: [DashboardActionRequest] = []
        fixture.context.perform = { requests.append($0) }

        fixture.router.open(address: "/home?more-info-entity-id=light.ceiling")
        await settle()

        #expect(fixture.moves() == ["/home"])
        #expect(requests == [.moreInfo(entityId: "light.ceiling")])
    }

    /// Right after launch the server's pages are not known yet: a link waits for them instead of
    /// being said to have no native version, and a remembered page is not lost.
    @Test func aLinkBeforeThePagesAreKnownIsFollowedOnceTheyAre() async {
        let fixture = makeFixture()
        fixture.dataSource.knowsThePages = false
        var requests: [DashboardActionRequest] = []
        fixture.context.perform = { requests.append($0) }

        fixture.router.restore(address: "/lovelace/rooms")
        fixture.router.open(address: "/lovelace/garden?more-info-entity-id=light.ceiling")
        fixture.router.showDetails(of: "switch.fan")
        await settle()

        #expect(fixture.moves().isEmpty)
        #expect(fixture.router.unsupportedAction == nil)
        #expect(requests.isEmpty)

        fixture.dataSource.knowsThePages = true
        fixture.router.dashboardDidChange()
        await settle()

        // The last page asked for wins.
        #expect(fixture.moves() == ["/lovelace/garden"])
        #expect(fixture.router.unsupportedAction == nil)
        #expect(requests == [.moreInfo(entityId: "switch.fan"), .moreInfo(entityId: "light.ceiling")])
    }

    @Test func aPageWithNoNativeVersionIsSaidOnceThePagesAreKnown() async {
        let fixture = makeFixture()
        fixture.dataSource.knowsThePages = false

        fixture.router.open(address: "/hacs")
        await settle()
        #expect(fixture.router.unsupportedAction == nil)

        fixture.dataSource.knowsThePages = true
        fixture.router.dashboardDidChange()
        await settle()

        #expect(fixture.router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/hacs"))
    }

    // MARK: - The built-in pages

    @Test func aBuiltInPageIsMovedToClosingWhatIsPresentedAndKeepsTheQueryItReads() async {
        let fixture = makeFixture()
        fixture.router.moreInfo = DashboardMoreInfoTarget(entityId: "light.a", sourceID: nil)

        fixture.router.open(address: "/history?entity_id=light.a&start_date=2026-01-01")
        await settle()
        #expect(fixture.router.moreInfo == nil)

        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)
        fixture.router.open(address: "/energy?period=week")
        await settle()
        #expect(fixture.router.areaSheet == nil)

        fixture.router.restore(address: "/todo?entity_id=todo.shopping")
        await settle()

        #expect(fixture.moves() == [
            "/history?entity_id=light.a&start_date=2026-01-01",
            "/energy",
            "/todo?entity_id=todo.shopping",
        ])
        #expect(fixture.router.unsupportedAction == nil)
    }

    @Test func aTapOpensABuiltInPageAsAPageOfItsOwn() {
        let fixture = makeFixture()
        fixture.router.moreInfo = DashboardMoreInfoTarget(entityId: "light.a", sourceID: nil)

        fixture.router.openPage("/logbook?entity_id=light.a")
        fixture.router.openPage("/profile?tab=security")

        #expect(fixture.moves() == ["/logbook?entity_id=light.a", "/profile"])
        #expect(fixture.router.moreInfo == nil)
        #expect(fixture.router.path.isEmpty)
    }

    @Test func aDashboardThatTurnsOutToBeTheMapIsMovedTo() async {
        let fixture = makeFixture()

        fixture.router.openPage("/places")
        await settle()
        #expect(fixture.moves() == ["/places"])
        #expect(fixture.router.path.isEmpty)

        let linked = makeFixture()
        linked.router.open(address: "/places")
        await settle()
        #expect(linked.moves() == ["/places"])
        #expect(linked.router.unsupportedAction == nil)
    }

    @Test func aBuiltInPageAskedForBeforeThePagesAreKnownIsNotLost() async {
        let fixture = makeFixture()
        fixture.dataSource.knowsThePages = false

        fixture.router.restore(address: "/logbook?entity_id=light.a")
        await settle()
        #expect(fixture.moves().isEmpty)

        fixture.dataSource.knowsThePages = true
        fixture.router.dashboardDidChange()
        await settle()

        #expect(fixture.moves() == ["/logbook?entity_id=light.a"])
    }

    @Test func anEntitysLinkNamesItInItsQuery() {
        #expect(NativeHomeRouter.entityId(inAddress: "/?more-info-entity-id=light.a") == "light.a")
        #expect(NativeHomeRouter.entityId(inAddress: "/lovelace?edit=1") == nil)
    }

    // MARK: - Where the app is

    @Test func leavingTheHomeDashboardClosesTheSheetOverIt() {
        let fixture = makeFixture()
        fixture.router.areaSheet = NativeHomeSheet(route: "areas-kitchen", sourceID: nil)

        fixture.router.didMove(to: "/home/lights")
        #expect(fixture.router.areaSheet != nil)

        fixture.router.didMove(to: "/lovelace")
        #expect(fixture.router.areaSheet == nil)
        #expect(fixture.router.address == "/lovelace")
    }

    @Test func addressesOfTheHomeDashboardAreItsViews() {
        #expect(NativeHomePath.viewPath(forAddress: "/home") == "overview")
        #expect(NativeHomePath.viewPath(forAddress: "/home/areas-kitchen") == "areas-kitchen")
        #expect(NativeHomePath.viewPath(forAddress: "/lovelace/rooms") == nil)
        #expect(NativeHomePath.viewPath(forAddress: nil) == nil)
        #expect(NativeHomePath.address(forViewPath: "overview") == "/home")
        #expect(NativeHomePath.address(forViewPath: "areas-kitchen") == "/home/areas-kitchen")
    }
}
