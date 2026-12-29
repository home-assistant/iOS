import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The voice assistants' pages are found by their address in full (the assistants the exposed
/// entities are shown for, the pipeline to run), come back from their route of a native stack, and
/// are pushed for an administrator from a tap and a link. So are Home Assistant Cloud's.
@MainActor
struct NativeSettingsPageVoiceTests {
    @Test(arguments: [
        ("/config/voice-assistants", VoiceRoute.assistants),
        ("/config/voice-assistants/", .assistants),
        ("/config/voice-assistants/assistants", .assistants),
        ("/config/voice-assistants/expose", .expose(assistants: [])),
        ("/config/voice-assistants/expose?assistants=conversation", .expose(assistants: ["conversation"])),
        (
            "/config/voice-assistants/expose?assistants=cloud.alexa,cloud.google_assistant&historyBack",
            .expose(assistants: ["cloud.alexa", "cloud.google_assistant"])
        ),
        ("/config/voice-assistants/debug", .debugRun(pipelineId: nil)),
        ("/config/voice-assistants/debug?pipeline=01hz", .debugRun(pipelineId: "01hz")),
        ("/config/voice-assistants/debug/01hz", .debug(pipelineId: "01hz")),
        ("/config/voice-assistants/assist/devices", .assistDevices),
        // What follows a `#` is none of the page's.
        ("/config/voice-assistants/expose?assistants=conversation#top", .expose(assistants: ["conversation"])),
        ("/config/voice-assistants#top", .assistants),
    ])
    func aVoiceAddressIsTheKitsPageWithItsIdsAndQuery(address: String, route: VoiceRoute) {
        #expect(NativeSettingsPage(address: address) == .voice(route))
    }

    /// The page Cloud opens at is the kit's to choose, by whether the server is signed in.
    @Test(arguments: [
        ("/config/cloud", CloudPage.start), ("/config/cloud/", .start), ("/config/cloud/start", .start),
        ("/config/cloud/login", .login), ("/config/cloud/register", .register), ("/config/cloud/account", .account),
        ("/config/cloud/forgot-password", .forgotPassword), ("/config/cloud/something-new", .unknown),
    ])
    func aCloudAddressIsTheKitsPage(address: String, page: CloudPage) {
        #expect(NativeSettingsPage(address: address) == .voice(.cloud(page)))
        #expect(NativeSettingsPage(route: NativeSettingsPage.voiceRoutePrefix + address) == .voice(.cloud(page)))
    }

    @Test(arguments: ["/config/voice", "/config/voice-assistant", "/config/voice-assistantsx", "/hacs"])
    func anyOtherAddressIsNoPage(address: String) {
        #expect(NativeSettingsPage(address: address) == nil)
    }

    /// The page that only listed the pipelines is gone from the app's own table.
    @Test func theAppsTableHasNoVoicePageOfItsOwn() {
        #expect(NativeConfigPage(address: "/config/voice-assistants") == nil)
        #expect(NativeConfigPage(address: "/config/voice-assistants/expose") == nil)
        #expect(!NativeConfigPage.fixedPages.contains { $0.addresses.contains { $0.contains("voice-assistants") } })
        #expect(NativeSettingsPage(route: "config:/config/voice-assistants") == nil)
    }

    @Test(arguments: [
        VoiceRoute.assistants, .expose(assistants: []), .expose(assistants: ["conversation", "cloud.alexa"]),
        .debugRun(pipelineId: nil), .debugRun(pipelineId: "01hz"), .debug(pipelineId: "01hz"), .assistDevices,
        .cloud(.start), .cloud(.login), .cloud(.register), .cloud(.forgotPassword), .cloud(.account),
    ])
    func aVoicePageComesBackFromItsRouteAndItsAddress(route: VoiceRoute) {
        let page = NativeSettingsPage.voice(route)
        #expect(NativeSettingsPage(route: page.route) == page)
        #expect(NativeSettingsPage(address: page.address) == page)
        #expect(page.route == NativeSettingsPage.voiceRoutePrefix + route.address)
        #expect(page.address == route.address)
        #expect(page.hashValue == NativeSettingsPage.voice(route).hashValue)
    }

    @Test func aRouteIsToldApartFromTheOtherKinds() {
        #expect(NativeSettingsPage.voice(.assistants).route == "voice:/config/voice-assistants/assistants")
        #expect(NativeSettingsPage.voiceRoutePrefix == "voice:")
        // A route names a page of its own kind only.
        #expect(NativeSettingsPage(route: "voice:/config/labels") == nil)
        #expect(NativeSettingsPage(route: "voice:/config/blueprint/dashboard") == nil)
        #expect(NativeSettingsPage(route: "registries:/config/voice-assistants") == nil)
        #expect(NativeSettingsPage(route: "automations:/config/voice-assistants") == nil)
        #expect(NativeSettingsPage(route: "voice:") == nil)
        #expect(NativeSettingsPage(route: "/config/voice-assistants") == nil)
        // Two pages are the same when their routes are.
        let pages: Set<NativeSettingsPage> = [
            .voice(.assistants), .voice(.assistants), .voice(.expose(assistants: [])),
            .voice(.expose(assistants: ["conversation"])), .automations(.blueprints), .registries(.labels),
            .config(.updates),
        ]
        #expect(pages.count == 6)
    }

    /// What the kit's rows lead to in other parts of the settings are pages the app draws.
    @Test func theRowsThatLeadOutOfTheSliceLeadToPages() {
        #expect(NativeSettingsPage(address: "/config/entities/entity/light.ceiling") != nil)
        #expect(NativeSettingsPage(address: "/config/devices/device/abc123") != nil)
    }

    // MARK: - The router

    private func router(isAdmin: Bool = true) -> (NativeHomeRouter, NativeHomeRouterDataSourceStub) {
        let router = NativeHomeRouter(context: DashboardContext())
        let dataSource = NativeHomeRouterDataSourceStub()
        dataSource.isAdmin = isAdmin
        router.dataSource = dataSource
        router.didMove(to: "/home")
        return (router, dataSource)
    }

    /// Polls `condition` while the main actor keeps turning, for ten seconds at most.
    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        for _ in 0 ..< 1000 where !condition() {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    @Test func aTapPushesAVoicePageWithItsIdAndItsQuery() {
        let (router, dataSource) = router()

        router.openPage("/config/voice-assistants")
        router.openPage("/config/voice-assistants/expose?assistants=cloud.alexa")
        router.openPage("/config/voice-assistants/debug/01hz")
        router.navigate(to: "/config/voice-assistants/debug?pipeline=01hz")

        #expect(router.path == [
            "voice:/config/voice-assistants/assistants",
            "voice:/config/voice-assistants/expose?assistants=cloud.alexa",
            "voice:/config/voice-assistants/debug/01hz",
            "voice:/config/voice-assistants/debug?pipeline=01hz",
        ])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aLinkPushesTheExposedEntitiesOfAnAssistant() async {
        let (router, dataSource) = router()

        router.open(address: "/config/voice-assistants/expose?assistants=conversation&historyBack=1")
        let isPushed = await waitUntil { !router.path.isEmpty }
        #expect(isPushed)

        #expect(router.path.count == 1)
        #expect(
            router.path.first.flatMap(NativeSettingsPage.init(route:))
                == .voice(.expose(assistants: ["conversation"]))
        )
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}
    }

    @Test func aVoicePageIsNotForSomeoneWhoIsNotAnAdministrator() async {
        let (router, dataSource) = router(isAdmin: false)

        router.openPage("/config/voice-assistants/expose")
        #expect(router.path.isEmpty)
        #expect(
            router.unsupportedAction?.message == L10n.NativeHome.Unsupported
                .page("/config/voice-assistants/expose")
        )

        router.unsupportedAction = nil
        router.open(address: "/config/voice-assistants")
        let isRefused = await waitUntil { router.unsupportedAction != nil }
        #expect(isRefused)
        #expect(router.path.isEmpty)
        #expect(router.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/voice-assistants"))
        withExtendedLifetime(dataSource) {}
    }

    /// Cloud's sign-in, which the assistants' page offers someone who is not signed in.
    @Test func aTapPushesCloudsSignInForAnAdministratorOnly() {
        let (router, dataSource) = router()
        router.openPage("/config/cloud/login")
        #expect(router.path == ["voice:/config/cloud/login"])
        #expect(router.unsupportedAction == nil)
        withExtendedLifetime(dataSource) {}

        let (another, anothersDataSource) = self.router(isAdmin: false)
        another.openPage("/config/cloud/login")
        #expect(another.path.isEmpty)
        #expect(another.unsupportedAction?.message == L10n.NativeHome.Unsupported.page("/config/cloud/login"))
        withExtendedLifetime(anothersDataSource) {}
    }

    @Test func aVoicePageIsNeitherAViewOfTheHomeNorTakenAwayWhenTheHomeChanges() {
        let (router, dataSource) = router()
        router.openPage("/config/voice-assistants/assist/devices")

        #expect(router.currentViewPath == NativeHomePath.overview)
        router.dashboardDidChange()
        #expect(router.path == ["voice:/config/voice-assistants/assist/devices"])
        withExtendedLifetime(dataSource) {}
    }

    // MARK: - The settings and the search

    @Test func theSettingsRowLeadsToCloud() {
        #expect(NativeSettingsPage(address: ConfigDashboardPage.cloud.path) == .voice(.cloud(.start)))
    }

    @Test func theSettingsRowAndTheSearchLeadToTheAssistants() throws {
        #expect(NativeSettingsPage(address: ConfigDashboardPage.voiceAssistants.path) == .voice(.assistants))
        let admin = NativeHomeSearchSettings.items(hass: HomeAssistantSnapshot(user: DashboardUser(
            id: "u",
            isAdmin: true
        )))
        let found = try #require(admin.first { $0.title == ConfigDashboardPage.voiceAssistants.title })
        #expect(found.kind == .setting)
        #expect(found.target == .setting("home_assistant." + ConfigDashboardPage.voiceAssistants.rawValue))
        #expect(
            NativeHomeSearchSettings.homeAssistantPage("home_assistant.voice_assistants")
                .flatMap { NativeSettingsPage(address: $0.path) } == .voice(.assistants)
        )
    }
}
