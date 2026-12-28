import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import WatchConnectivity

/// What the phone prepares for the watch's home dashboard, from the answers of a server made up here.
@MainActor
@Suite(.sharedState)
struct WatchHomeDashboardFeedTests {
    /// Answers what it is given an answer for, and refuses the rest.
    private struct FakeServer: DashboardServerAsking {
        var answers: [DashboardServerQuestion: HADashboardValue]

        func answer(to question: DashboardServerQuestion) async -> HADashboardValue? {
            answers[question]
        }
    }

    private static let registries: [DashboardServerQuestion: HADashboardValue] = [
        .config: ["components": ["light"], "state": "RUNNING"],
        .areas: [["area_id": "kitchen", "name": "Kitchen"]],
        .entities: ["entities": [["ei": "light.kitchen", "ai": "kitchen"]]],
    ]

    private func withDirectory(_ body: () async throws -> Void) async throws {
        let directory = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: directory) }
        try await WatchHomeDashboardStore.$directoryOverride.withValue(directory, operation: body)
    }

    @Test func writesWhatTheWatchReads() async throws {
        try await withDirectory {
            let server = FakeServer(answers: Self.registries)
            let contents = await WatchHomeDashboardFeed.contents(from: server, serverId: "s1", componentIcons: nil)
            let read = try #require(contents.flatMap(DashboardCacheContents.init(data:)))

            #expect(read.responses[DashboardServerData.Key.areas] == Self.registries[.areas])
            #expect(read.responses[DashboardServerData.Key.entities] == Self.registries[.entities])
        }
    }

    /// The same answers are the same bytes, which is what keeps them from being sent again.
    @Test func writesTheSameAnswersTheSameWay() async throws {
        try await withDirectory {
            let server = FakeServer(answers: Self.registries)
            let first = await WatchHomeDashboardFeed.contents(from: server, serverId: "s1", componentIcons: nil)
            try WatchHomeDashboardStore.save(#require(first), serverId: "s1")

            let second = await WatchHomeDashboardFeed.contents(from: server, serverId: "s1", componentIcons: nil)
            let changed = try WatchHomeDashboardStore.save(#require(second), serverId: "s1")
            #expect(!changed)
        }
    }

    /// An answer that doesn't come this time leaves the one there was.
    @Test func keepsWhatTheServerLastAnswered() async throws {
        try await withDirectory {
            var answers = Self.registries
            answers[.themes] = ["themes": ["Night": ["primary-color": "blue"]]]
            answers[.devices] = [["id": "lamp", "area_id": "kitchen"]]
            let complete = await WatchHomeDashboardFeed.contents(
                from: FakeServer(answers: answers),
                serverId: "s1",
                componentIcons: nil
            )
            try WatchHomeDashboardStore.save(#require(complete), serverId: "s1")

            let server = FakeServer(answers: Self.registries)
            let contents = await WatchHomeDashboardFeed.contents(from: server, serverId: "s1", componentIcons: nil)
            let read = try #require(contents.flatMap(DashboardCacheContents.init(data:)))

            #expect(read.responses[DashboardServerData.Key.themes] == answers[.themes])
            #expect(read.responses[DashboardServerData.Key.devices] == answers[.devices])
        }
    }

    @Test func hasNothingWithoutTheRegistries() async throws {
        try await withDirectory {
            let contents = await WatchHomeDashboardFeed.contents(
                from: FakeServer(answers: [:]),
                serverId: "s1",
                componentIcons: nil
            )
            #expect(contents == nil)
        }
    }

    /// The icons go along, and an update without them leaves the ones there were.
    @Test func carriesTheComponentIcons() async throws {
        try await withDirectory {
            let server = FakeServer(answers: Self.registries)
            let icons = ["sensor": ["temperature": EntityComponentIcon(
                defaultIcon: "mdi:thermometer",
                state: nil,
                range: nil
            )]]
            let first = await WatchHomeDashboardFeed.contents(from: server, serverId: "s1", componentIcons: icons)
            try WatchHomeDashboardStore.save(#require(first), serverId: "s1")

            let contents = await WatchHomeDashboardFeed.contents(from: server, serverId: "s1", componentIcons: nil)
            let read = try #require(contents.flatMap(DashboardCacheContents.init(data:)))

            #expect(WatchHomeDashboardIcons.icons(in: read.responses) == icons)
        }
    }

    // MARK: - Refreshing

    private final class Handle: WCTransferHandle {}

    /// A session with a watch, which has the app or doesn't.
    private final class FakeSession: WCSessionProtocol {
        var delegateProxy: WCSessionDelegate?
        var activationStateProxy: WCSessionActivationState = .activated
        var isReachableProxy = false
        var hasContentPendingProxy = false
        var applicationContextProxy: [String: Any] = [:]
        var receivedApplicationContextProxy: [String: Any] = [:]
        var outstandingUserInfoTransfersProxy: [[String: Any]] = []
        var isPairedProxy = true
        var isWatchAppInstalledProxy: Bool
        var isComplicationEnabledProxy = false
        var remainingComplicationUserInfoTransfersProxy = 0
        var watchDirectoryURLProxy: URL?

        init(isWatchAppInstalled: Bool) {
            self.isWatchAppInstalledProxy = isWatchAppInstalled
        }

        func activateProxy() {}
        func sendMessageProxy(
            _ message: [String: Any],
            replyHandler: (([String: Any]) -> Void)?,
            errorHandler: ((Error) -> Void)?
        ) {}
        func updateApplicationContextProxy(_ applicationContext: [String: Any]) throws {}
        func transferUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle { Handle() }
        func transferFileProxy(_ file: URL, metadata: [String: Any]?) -> WCTransferHandle { Handle() }
        func transferCurrentComplicationUserInfoProxy(_ userInfo: [String: Any]) -> WCTransferHandle { Handle() }
    }

    private func communicator(isWatchAppInstalled: Bool = true) -> WatchConnectivityManager {
        let manager = WatchConnectivityManager(session: FakeSession(isWatchAppInstalled: isWatchAppInstalled))
        // Read once up front, as activating the session does.
        manager.notifyWatchState()
        return manager
    }

    /// The servers' answers are kept, those of a server that is gone are not, and the watch is only sent
    /// anything when something changed.
    @Test func refreshingKeepsEveryServerAndSendsOnlyChanges() async throws {
        let home = NativeHomeServerStub()
        let icons: EntityComponentIconsMap = ["light": ["_": EntityComponentIcon(
            defaultIcon: "mdi:lightbulb",
            state: nil,
            range: nil
        )]]
        Current.entityComponentIcons = { NativeHomeIconsStub(stored: icons) }
        let serverId = home.server.identifier.rawValue
        var sent = 0

        try await withDirectory {
            try WatchHomeDashboardStore.save(Data("{}".utf8), serverId: "gone")

            await WatchHomeDashboardFeed.refresh(using: communicator(), send: { sent += 1 })
            #expect(sent == 1)
            #expect(WatchHomeDashboardStore.serverIds == [serverId])
            let contents = WatchHomeDashboardStore.load(serverId: serverId)
            let read = try #require(contents.flatMap(DashboardCacheContents.init(data:)))
            #expect(read.responses[DashboardServerData.Key.areas] != nil)
            #expect(WatchHomeDashboardIcons.icons(in: read.responses) == icons)

            await WatchHomeDashboardFeed.refresh(using: communicator(), send: { sent += 1 })
            #expect(sent == 1)
        }
    }

    @Test func refreshingAsksForIconsTheAppDoesNotHave() async throws {
        let home = NativeHomeServerStub()
        let icons = NativeHomeIconsStub()
        Current.entityComponentIcons = { icons }

        try await withDirectory {
            // The push it asks for is skipped: no watch is paired with whatever runs the tests.
            await WatchHomeDashboardFeed.refresh(using: communicator())
            #expect(icons.fetches == 1)
            #expect(WatchHomeDashboardStore.serverIds == [home.server.identifier.rawValue])
        }
    }

    @Test func refreshingDoesNothingWithoutTheWatchApp() async throws {
        let home = NativeHomeServerStub()
        var asked = 0

        try await withDirectory {
            await WatchHomeDashboardFeed.refresh(
                using: communicator(isWatchAppInstalled: false),
                asking: { _ in
                    asked += 1
                    return FakeServer(answers: Self.registries)
                }
            )
            #expect(asked == 0)
            #expect(WatchHomeDashboardStore.load(serverId: home.server.identifier.rawValue) == nil)
        }
    }

    @Test func refreshingDoesNothingOutsideTestFlight() async throws {
        let home = NativeHomeServerStub()
        Current.isTestFlight = false
        var asked = 0

        try await withDirectory {
            await WatchHomeDashboardFeed.refresh(
                using: communicator(),
                asking: { _ in
                    asked += 1
                    return FakeServer(answers: Self.registries)
                }
            )
            #expect(asked == 0)
            #expect(WatchHomeDashboardStore.load(serverId: home.server.identifier.rawValue) == nil)
        }
    }

    /// A server that doesn't answer keeps what it last said.
    @Test func refreshingKeepsWhatAnUnreachableServerLastSaid() async throws {
        let home = NativeHomeServerStub()
        let serverId = home.server.identifier.rawValue
        var sent = 0

        try await withDirectory {
            try WatchHomeDashboardStore.save(Data("last".utf8), serverId: serverId)
            await WatchHomeDashboardFeed.refresh(
                using: communicator(),
                asking: { _ in FakeServer(answers: [:]) },
                send: { sent += 1 }
            )
            #expect(sent == 0)
            #expect(WatchHomeDashboardStore.load(serverId: serverId) == Data("last".utf8))
        }
    }

    /// Nothing is sent when what was read can't be kept: here, because a file is where the folder goes.
    @Test func refreshingSendsNothingItCouldNotKeep() async throws {
        let home = NativeHomeServerStub()
        let file = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try Data().write(to: file)
        defer { try? FileManager.default.removeItem(at: file) }
        var sent = 0

        await WatchHomeDashboardStore.$directoryOverride.withValue(file) {
            await WatchHomeDashboardFeed.refresh(
                using: communicator(),
                asking: { _ in FakeServer(answers: Self.registries) },
                send: { sent += 1 }
            )
        }
        #expect(sent == 0)
        #expect(home.servers.all.count == 1)
    }

    @Test func refreshingOnlyWhatIsMissingLeavesTheRest() async throws {
        let home = NativeHomeServerStub()
        let serverId = home.server.identifier.rawValue
        func refreshMissing() async {
            await WatchHomeDashboardFeed.refresh(
                onlyMissing: true,
                using: communicator(),
                asking: { _ in FakeServer(answers: Self.registries) },
                send: {}
            )
        }

        try await withDirectory {
            try WatchHomeDashboardStore.save(Data("last".utf8), serverId: serverId)
            await refreshMissing()
            #expect(WatchHomeDashboardStore.load(serverId: serverId) == Data("last".utf8))

            WatchHomeDashboardStore.removeAll(except: [])
            await refreshMissing()
            #expect(WatchHomeDashboardStore.serverIds == [serverId])
        }
    }

    /// What is asked for during a refresh isn't lost: the servers are read once more after it.
    @Test func refreshingAgainMeanwhileReadsOnceMore() async throws {
        let home = NativeHomeServerStub()
        let communicator = communicator()
        let server = AskingAgainServer(answers: Self.registries) {
            await WatchHomeDashboardFeed.refresh(using: communicator)
        }
        var asked = 0

        try await withDirectory {
            await WatchHomeDashboardFeed.refresh(
                using: communicator,
                asking: { _ in
                    asked += 1
                    return server
                },
                send: {}
            )
            #expect(asked == 2)
            #expect(home.servers.all.count == 1)
        }
    }

    /// Asks for something of its own the first time it is asked for the areas.
    @MainActor
    private final class AskingAgainServer: DashboardServerAsking {
        private let answers: [DashboardServerQuestion: HADashboardValue]
        private let askAgain: @MainActor () async -> Void
        private var hasAskedAgain = false

        init(answers: [DashboardServerQuestion: HADashboardValue], askAgain: @escaping @MainActor () async -> Void) {
            self.answers = answers
            self.askAgain = askAgain
        }

        func answer(to question: DashboardServerQuestion) async -> HADashboardValue? {
            if question == .areas, !hasAskedAgain {
                hasAskedAgain = true
                await askAgain()
            }
            return answers[question]
        }
    }
}
