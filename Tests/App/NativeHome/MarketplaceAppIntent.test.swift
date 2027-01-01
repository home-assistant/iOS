import Foundation
import HADashboardKit
import HADashboardPanelsKit
import HAKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The Marketplace pages' hidden intent: every request of the pages goes out as they write it, nothing else
/// does, and a refusal keeps the code the pages act on.
///
/// `.isolatedEnvironment`: the server and its API are installed per test.
@Suite(.isolatedEnvironment)
@MainActor
struct MarketplaceAppIntentTests {
    private static let requests: [MarketplaceServerRequest] = [
        .info, .acceptWarning, .connectGitHub, .repositories, .detect(address: "owner/name"),
        .add(address: "owner/name", type: .plugin), .remove(id: "1"), .dismissNew(types: [.theme]),
        .dismissNewRepository(id: "1"), .repository(id: "1"), .releases(id: "1"),
        .install(id: "1", version: "2.0.0", confirmsReplacingBuiltIn: true), .uninstall(id: "1"),
        .setPreReleases(id: "1", isIncluded: true), .refresh(id: "1"),
    ]

    @Test func theIntentIsNotOfferedInShortcuts() {
        #expect(!MarketplaceAppIntent.isDiscoverable)
    }

    @Test func everyRequestOfThePagesIsSentAsTheyWriteIt() async throws {
        var commands: Set<DashboardServerCommand> = []
        for request in Self.requests {
            let stub = DashboardTestServer.install(respond: { _ in .success(HAData(value: ["answer": 1])) })
            let answer = await DashboardServerClient(server: stub.server).marketplace(request)

            let value = try answer.get()
            #expect(value["answer"] == 1)
            let sent = try #require(stub.sentCommands.first)
            #expect(stub.sentCommands.count == 1)
            let parts = try #require(DashboardServerClient.marketplaceParts(of: request.webSocketMessage))
            #expect(sent == parts.name)
            // Field for field, as the pages write them.
            let fields = try #require(parts.fields.anyValue as? [String: Any])
            let data = try #require(stub.connection.sent.last?.data)
            #expect(NSDictionary(dictionary: data) == NSDictionary(dictionary: fields), "\(request)")
            let command = try #require(DashboardServerCommand(rawValue: sent))
            #expect(command.changesServer == request.changesServer)
            commands.insert(command)
        }
        #expect(commands == Set(MarketplaceAppIntent.fields.keys))
    }

    @Test(arguments: [
        ("config/core/update", "{}"),
        ("marketplace/info", #"{"repository":"1"}"#),
        ("marketplace/repository/install", #"{"repository":"1","path":"/config"}"#),
        ("marketplace/repository/uninstall", "[]"),
        ("marketplace/repository/uninstall", ""),
        ("marketplace/anything", "{}"),
    ])
    func whatIsNotThePagesIsRefusedAndNothingIsSent(command: String, dataJSON: String) async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        let intent = MarketplaceAppIntent()
        intent.serverId = stub.server.identifier.rawValue
        intent.command = command
        intent.dataJSON = dataJSON
        await #expect(throws: ShortcutAppIntentError.self) {
            try await intent.perform()
        }
        #expect(stub.sentCommands.isEmpty)
    }

    @Test func whatReadsFromGitHubIsWaitedForLonger() {
        #expect(MarketplaceAppIntent.timeout(of: .marketplaceInstall) == MarketplaceAppIntent.longTimeout)
        #expect(MarketplaceAppIntent.timeout(of: .marketplaceDetectRepository) == MarketplaceAppIntent.longTimeout)
        #expect(MarketplaceAppIntent.timeout(of: .marketplaceInfo) == nil)
        #expect(MarketplaceAppIntent.timeout(of: .marketplaceRepositories) == nil)
    }

    @Test func aRefusalKeepsTheCodeThePagesActOn() async {
        let stub = DashboardTestServer.install(respond: { _ in
            .failure(.external(.init(code: "github_not_connected", message: "Connect GitHub first")))
        })
        let answer = await DashboardServerClient(server: stub.server).marketplace(.add(address: "a/b", type: .theme))
        #expect(answer == .failure(MarketplaceServerError(
            code: .gitHubNotConnected,
            message: "Connect GitHub first"
        )))
        let limited = DashboardServerClient.marketplaceError(HAError.external(.init(
            code: "github_rate_limited",
            message: "Try again at 10:00",
            translationDomain: "marketplace",
            translationKey: "rate_limited",
            translationPlaceholders: ["time": "10:00"]
        )))
        #expect(limited.translationKey == "component.marketplace.exceptions.rate_limited.message")
        #expect(limited.translationPlaceholders == ["time": "10:00"])
        let timedOut = DashboardServerClient.marketplaceError(HomeAssistantRESTError.tokenUnavailable)
        #expect(timedOut.code == .unknown)
        #expect(timedOut.message?.isEmpty == false)
    }

    @Test func everySubscriptionOfThePagesIsOneTheAppFollows() throws {
        for subscription in MarketplaceServerSubscription.allCases {
            let parts = try #require(DashboardServerClient.marketplaceParts(of: subscription.webSocketMessage))
            let name = try #require(DashboardServerSubscription(rawValue: parts.name))
            #expect(DashboardServerClient.marketplaceSubscriptions.contains(name))
            #expect(!name.startsOnServer)
        }
        #expect(DashboardServerClient.marketplaceParts(of: "text") == nil)
        #expect(DashboardServerClient.marketplaceParts(of: ["signal": "x"]) == nil)
    }

    // MARK: - What the pages follow

    @Test func whatTheMarketplaceSaysIsFollowedUntilTheStreamIsLetGo() async throws {
        for subscription in MarketplaceServerSubscription.allCases {
            let parts = try #require(DashboardServerClient.marketplaceParts(of: subscription.webSocketMessage))
            let stub = DashboardTestServer.install(
                respond: { _ in .success(.empty) },
                events: [parts.name: [["id": "1"]]]
            )
            var first: HADashboardValue?
            for await message in stub.client.marketplaceEvents(subscription) {
                first = message
                break
            }
            #expect(first == ["id": "1"])
            let sent = try #require(stub.connection.subscriptions.first { $0.type.command == parts.name })
            let fields = try #require(parts.fields.anyValue as? [String: Any])
            #expect(NSDictionary(dictionary: sent.data) == NSDictionary(dictionary: fields), "\(subscription)")
        }
    }

    @Test func aServerThatRefusesTheEventsEndsTheStream() async {
        let stub = DashboardTestServer.install(respond: { _ in .success(.empty) })
        for await message in stub.client.marketplaceEvents(.config) {
            Issue.record("A refused subscription says nothing: \(message)")
        }
    }

    @Test func nothingIsFollowedOnAServerThatCannotBeReached() async {
        let client = DashboardServerClient(server: DashboardTestServer.installUnreachable())
        for await message in client.marketplaceEvents(.config) {
            Issue.record("There is nobody to hear from: \(message)")
        }
    }
}
