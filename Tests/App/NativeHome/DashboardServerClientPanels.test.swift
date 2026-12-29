import Foundation
import HADashboardKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What the pages behind a dashboard ask of the server: the media browser, the profile, the
/// recorder's statistics, the settings' registries and the system pages. Each request goes out as
/// its own command and comes back as the server's reply, or what it said went wrong.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct DashboardServerClientPanelsTests {
    // MARK: - Media

    @Test func theMediaOfThisDeviceIsBrowsedFromTheServersSources() async throws {
        let stub = DashboardTestServer.install(replies: [
            "media_source/browse_media": ["title": "Media", "media_content_id": "media-source://", "can_expand": true],
        ])
        let root = try await stub.client.browseMedia(player: .thisDevice, item: nil).get()
        #expect(root.title == "Media")
        #expect(root.canExpand)
        try #expect(#require(stub.sentData(.browseMediaSource)).isEmpty)
    }

    @Test func aPlayersFolderIsBrowsedByItsContent() async throws {
        let stub = DashboardTestServer.install(replies: [
            "media_player/browse_media": ["title": "Albums", "media_content_id": "albums"],
        ])
        let folder = MediaBrowseItem(
            title: "Library",
            contentType: "library",
            contentId: "library-id",
            mediaClass: MediaClass(serverValue: "directory")
        )
        let item = try await stub.client.browseMedia(player: .entity("media_player.tv"), item: folder).get()
        #expect(item.contentId == "albums")
        let sent = try #require(stub.sentData(.browseMediaPlayer))
        #expect(sent["entity_id"] as? String == "media_player.tv")
        #expect(sent["media_content_type"] as? String == "library")
        #expect(sent["media_content_id"] as? String == "library-id")
    }

    @Test func aFolderOfThisDeviceIsBrowsedByItsIdAlone() async throws {
        let stub = DashboardTestServer.install(replies: ["media_source/browse_media": ["title": "Sounds"]])
        let folder = MediaBrowseItem(
            title: "Sounds",
            contentType: "app",
            contentId: "media-source://sounds",
            mediaClass: MediaClass(serverValue: "app")
        )
        _ = try await stub.client.browseMedia(player: .thisDevice, item: folder).get()
        let sent = try #require(stub.sentData(.browseMediaSource))
        #expect(sent["media_content_id"] as? String == "media-source://sounds")
        #expect(sent["media_content_type"] == nil)
    }

    @Test func aFolderThatIsNotOneIsAFailureWithoutWords() async {
        let stub = DashboardTestServer.install(replies: ["media_player/browse_media": ["children": []]])
        let result = await stub.client.browseMedia(player: .entity("media_player.tv"), item: nil)
        #expect(result == .failure(DashboardPanelError(message: nil)))
    }

    @Test func aRefusedFolderSaysWhatWentWrong() async throws {
        let stub = DashboardTestServer.install()
        let result = await stub.client.browseMedia(player: .thisDevice, item: nil)
        guard case let .failure(error) = result else {
            Issue.record("Expected a failure, got \(result)")
            return
        }
        #expect(error.message != nil)
    }

    @Test func aPieceOfMediaIsResolvedToWhereItIsFetched() async throws {
        let stub = DashboardTestServer.install(replies: [
            "media_source/resolve_media": ["url": "/media/a.mp3", "mime_type": "audio/mpeg"],
        ])
        let media = try await stub.client.resolveMedia(contentId: "media-source://a").get()
        #expect(media == ResolvedMedia(url: "/media/a.mp3", mimeType: "audio/mpeg"))
        try #expect(#require(stub.sentData(.resolveMediaSource))["media_content_id"] as? String == "media-source://a")
    }

    @Test func mediaThatCannotBeResolvedIsAFailure() async {
        let stub = DashboardTestServer.install(replies: ["media_source/resolve_media": ["mime_type": "audio/mpeg"]])
        await #expect(stub.client.resolveMedia(contentId: "a") == .failure(DashboardPanelError(message: nil)))
    }

    // MARK: - Profile

    @Test(arguments: [
        (ProfileServerRequest.currentUser, DashboardServerCommand.currentUser),
        (.userData(.language), .frontendUserData),
        (.saveUserData(.language, ["language": "nl"]), .setFrontendUserData),
        (.saveUserData(.core, ["apps_info_dismissed": true]), .setFrontendUserData),
        (.themes, .themes),
        (.panels, .panels),
        (.dashboards, .lovelaceDashboards),
        (.refreshTokens, .refreshTokens),
        (.changePassword(current: "old", new: "new"), .changePassword),
        (.deleteRefreshToken(id: "token"), .deleteRefreshToken),
        (.deleteAllRefreshTokens(type: .normal, includingCurrent: false), .deleteAllRefreshTokens),
        (.setRefreshTokenExpiry(id: "token", isEnabled: true), .setRefreshTokenExpiry),
        (.createLongLivedAccessToken(name: "Script"), .createLongLivedAccessToken),
        (.disableMFAModule(id: "totp"), .deposeMFA),
        (.updateOwnProfile(name: "Alex", picture: .unchanged), .updateOwnProfile),
        (.updateOwnProfile(name: nil, picture: .set("/api/image/serve/a/512x512")), .updateOwnProfile),
    ])
    func aProfileRequestIsSentAsItsCommand(
        request: ProfileServerRequest,
        command: DashboardServerCommand
    ) async throws {
        let stub = DashboardTestServer.install(replies: [command.rawValue: ["ok": true]])
        let reply = try await stub.client.profile(request).get()
        #expect(reply == ["ok": true])
        let sent = try #require(stub.sentData(command))
        #expect(HADashboardValue(any: sent) == request.data)
    }

    @Test func clearingTheProfilePictureSendsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        _ = try await stub.client.profile(.updateOwnProfile(name: nil, picture: .cleared)).get()
        let sent = try #require(stub.sentData(.updateOwnProfile))
        #expect(sent.count == 1)
        #expect(sent["picture"] is NSNull)
    }

    @Test func aProfileRequestWithAnEmptyReplyIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        try await #expect(stub.client.profile(.refreshTokens).get() == .null)
    }

    @Test func aRefusedProfileRequestSaysWhatWentWrong() async {
        let stub = DashboardTestServer.install()
        let result = await stub.client.profile(.currentUser)
        #expect((try? result.get()) == nil)
    }

    // MARK: - Recorder

    @Test func aStatisticsGraphsStatisticsAreReadByStatistic() async throws {
        let stub = DashboardTestServer.install(replies: [
            "recorder/statistics_during_period": [
                "sensor.power": [["start": 0, "end": 3_600_000, "mean": 2]],
                "sensor.other": "not a list",
            ],
        ])
        let request = DashboardStatisticsRequest(
            statisticIds: ["sensor.power"],
            start: Date(timeIntervalSince1970: 0),
            period: .hour,
            types: [.mean]
        )
        let statistics = try await #require(stub.client.statisticsDuringPeriod(request))
        #expect(statistics["sensor.power"] == [DashboardStatisticsPoint(
            start: Date(timeIntervalSince1970: 0),
            end: Date(timeIntervalSince1970: 3600),
            mean: 2
        )])
        #expect(statistics["sensor.other"] == [])
        let sent = try #require(stub.sentData(.statistics))
        #expect(sent["period"] as? String == "hour")
    }

    @Test func aStatisticCardsFiguresAreReadByName() async throws {
        let stub = DashboardTestServer.install(replies: [
            "recorder/statistic_during_period": ["max": 12.5, "min": "none"],
        ])
        let request = DashboardStatisticRequest(
            statisticId: "sensor.power",
            start: Date(timeIntervalSince1970: 0),
            end: Date(timeIntervalSince1970: 60)
        )
        await #expect(stub.client.statisticDuringPeriod(request) == ["max": 12.5])
        try #expect(#require(stub.sentData(.statisticDuringPeriod))["statistic_id"] as? String == "sensor.power")
    }

    @Test func theRecordersMetadataIsReadByStatistic() async throws {
        let stub = DashboardTestServer.install(replies: [
            "recorder/get_statistics_metadata": [
                ["statistic_id": "sensor.a", "statistics_unit_of_measurement": "W"],
                ["statistic_id": "sensor.a", "statistics_unit_of_measurement": "kW"],
                ["name": "no id"],
            ],
        ])
        let metadata = await stub.client.statisticsMetadata(["sensor.a"])
        #expect(metadata == ["sensor.a": DashboardStatisticMetadata(statisticId: "sensor.a", unit: "W")])
        try #expect(#require(stub.sentData(.statisticsMetadata))["statistic_ids"] as? [String] == ["sensor.a"])
    }

    @Test func theRecorderIsNotAskedAboutNothing() async {
        let stub = DashboardTestServer.install()
        await #expect(stub.client.statisticsMetadata([]).isEmpty)
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func aRecorderReadTheServerRefusedIsNil() async {
        let stub = DashboardTestServer.install()
        let client = stub.client
        let statistics = DashboardStatisticsRequest(
            statisticIds: ["sensor.power"],
            start: Date(),
            period: .day,
            types: [.change]
        )
        await #expect(client.statisticsDuringPeriod(statistics) == nil)
        await #expect(client.statisticDuringPeriod(DashboardStatisticRequest(
            statisticId: "sensor.power",
            start: Date(),
            end: Date()
        )) == nil)
        await #expect(client.statisticsMetadata(["sensor.power"]).isEmpty)
    }

    // MARK: - Registries

    @Test(arguments: [
        (ConfigServerRequest.areas, DashboardServerCommand.areaRegistry),
        (.floors, .floorRegistry),
        (.devices, .deviceRegistry),
        (.entities, .fullEntityRegistry),
        (.configEntries(types: [.device, .hub]), .configEntries),
        (.labels, .labelRegistry),
        (.categories(scope: .automation), .categoryRegistry),
        (.tags, .tags),
        (.persons, .persons),
        (.zones, .zones),
        (.users, .users),
        (.related(.device, id: "abc"), .related),
        (.automationConfiguration(entityId: "automation.morning"), .automationConfiguration),
        (.scriptConfiguration(entityId: "script.wake"), .scriptConfiguration),
    ])
    func aSettingsPageReadsItsRegistry(request: ConfigServerRequest, command: DashboardServerCommand) async throws {
        let stub = DashboardTestServer.install(replies: [command.rawValue: [["id": "1"]]])
        try await #expect(stub.client.config(request).get() == [["id": "1"]])
        let sent = try #require(stub.sentData(command))
        #expect(HADashboardValue(any: sent) == request.data)
    }

    @Test func aRegistryWithAnEmptyReplyIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        try await #expect(stub.client.config(.tags).get() == .null)
    }

    @Test func aRefusedRegistrySaysWhatWentWrong() async {
        let stub = DashboardTestServer.install()
        await #expect((try? stub.client.config(.areas).get()) == nil)
    }

    // MARK: - System

    @Test(arguments: [
        SystemServerRequest.coreConfiguration,
        .systemLog,
        .setLocationName("Cabin"),
        .network,
        .networkURLs,
        .hardware,
        .supervisor(.host),
        .databaseUsage(refresh: true),
        .backups,
        .createBackup,
        .analytics,
        .setAnalytics(AnalyticsPreferences(base: true)),
        .assistPipelines,
        .exposedEntities,
        .dashboards,
        .panels,
        .actions,
        .performAction(domain: "light", service: "turn_on", data: [:], target: nil, returnsResponse: false),
        .statisticIds,
        .validateStatistics,
        .fireEvent(type: "test", data: [:]),
        .parseSentences(["turn on the lights"], language: "en"),
    ])
    func aSystemPageSendsItsCommand(request: SystemServerRequest) async throws {
        let command = try #require(DashboardServerClient.command(for: request))
        let stub = DashboardTestServer.install(replies: [command.rawValue: ["ok": true]])
        try await #expect(stub.client.system(request).get() == ["ok": true])
        #expect(stub.sentCommands == [command.rawValue])
    }

    @Test func theLogFileAndTheConfigurationCheckAreNoCommands() {
        #expect(DashboardServerClient.command(for: .errorLog) == nil)
        #expect(DashboardServerClient.command(for: .checkConfiguration) == nil)
    }

    @Test func aSystemPageWithAnEmptyReplyIsNull() async throws {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        try await #expect(stub.client.system(.backups).get() == .null)
    }

    @Test func aRefusedSystemPageSaysWhatWentWrong() async {
        let stub = DashboardTestServer.install()
        await #expect((try? stub.client.system(.network).get()) == nil)
    }

    // MARK: - Data entry flows

    @Test func theIntegrationsToAddAreReadOverTheWebSocket() async throws {
        let stub = DashboardTestServer.install(replies: [
            "integration/descriptions": ["core": ["integration": ["hue": ["name": "Philips Hue"]]]],
        ])
        let reply = try await stub.client.dataEntryFlow(.integrationDescriptions, language: "en").get()
        #expect(reply["core"]?["integration"]?["hue"]?["name"] == "Philips Hue")
        #expect(stub.sentCommands.contains("integration/descriptions"))
    }

    /// Every kind of words a page of the settings can ask for is asked of the server.
    @Test(arguments: FrontendTranslationCategory.allCases)
    func aPagesWordsAreReadInTheUsersLanguage(category: FrontendTranslationCategory) async throws {
        let key = "component.hue.\(category.rawValue).step.init.title"
        let stub = DashboardTestServer.install(replies: [
            "frontend/get_translations": ["resources": [key: "Pick a bridge"]],
        ])
        let reply = try await stub.client.dataEntryFlow(
            .translations(category: category, integrations: ["hue"]),
            language: "pt-BR"
        ).get()
        #expect(reply["resources"]?[key] == "Pick a bridge")
        let sent = try #require(stub.sentData(.translations))
        #expect(sent["language"] as? String == "pt-BR")
        #expect(sent["category"] as? String == category.rawValue)
        #expect(sent["integration"] as? [String] == ["hue"])
    }

    @Test func wordsOfAnotherCategoryAreNotRead() async {
        let stub = DashboardTestServer.install(replies: ["frontend/get_translations": ["resources": [:]]])
        let intent = GetFrontendTranslationsAppIntent(
            serverId: stub.server.identifier.rawValue,
            language: "en",
            category: "exceptions"
        )
        await #expect(throws: ShortcutAppIntentError.self) {
            try await intent.perform()
        }
        #expect(!stub.sentCommands.contains("frontend/get_translations"))
    }

    @Test func aFlowOfAKindTheAppDoesNotKnowIsNotStarted() async {
        let stub = DashboardTestServer.install()
        let result = await stub.client.dataEntryFlow(.create(type: .unknown, body: [:]), language: "en")
        #expect((try? result.get()) == nil)
        #expect(stub.sentCommands.isEmpty)
    }
}
