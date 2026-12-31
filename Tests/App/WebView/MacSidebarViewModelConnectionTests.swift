import GRDB
import HAKit
import HAKit_Mocks
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The native sidebar fed from a mocked connection: the panels, user and preferences it subscribes
/// to, the fallback for cores without the user data subscription, the notification badge, and the
/// edits it saves back.
@Suite(.sharedState)
@MainActor
struct MacSidebarViewModelConnectionTests {
    private struct Context {
        let viewModel: MacSidebarViewModel
        let connection: HAMockConnection
    }

    private func withViewModel(_ body: (Context) async throws -> Void) async throws {
        let previousCachedApis = Current.cachedApis
        defer { Current.cachedApis = previousCachedApis }
        let suiteName = "MacSidebarViewModelConnectionTests"
        let userDefaults = try #require(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        defer { userDefaults.removePersistentDomain(forName: suiteName) }

        let server = Server.fake()
        let api = HomeAssistantAPI(server: server)
        let connection = HAMockConnection()
        api.connection = connection
        Current.setCachedApi(api, for: server.identifier)

        let viewModel = MacSidebarViewModel(
            server: server,
            overlayState: WebFrontendOverlayState(),
            snapshotStore: MacSidebarSnapshotStore(userDefaults: userDefaults)
        )
        try await body(Context(viewModel: viewModel, connection: connection))
        viewModel.stop()
    }

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(10)
        while !condition(), Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return condition()
    }

    private static let panels: [String: Any] = [
        "lovelace": ["component_name": "lovelace", "url_path": "lovelace", "title": "Overview"],
        "energy": ["component_name": "energy", "url_path": "energy", "title": "Energy", "icon": "mdi:lightning-bolt"],
        "map": ["component_name": "map", "url_path": "map", "title": "Map", "icon": "mdi:map"],
        "config": [
            "component_name": "config",
            "url_path": "config",
            "title": "Settings",
            "icon": "mdi:cog",
            "require_admin": true,
        ],
    ]

    /// Answers every request sent so far the way a core would.
    private func answerRequests(on connection: HAMockConnection, from answered: inout Int) {
        while answered < connection.pendingRequests.count {
            let pending = connection.pendingRequests[answered]
            answered += 1
            let data: HAData = switch pending.request.type.command {
            case "get_panels":
                .dictionary(Self.panels)
            case "auth/current_user":
                .dictionary(["id": "user", "name": "Jane", "is_owner": true, "is_admin": true])
            case "frontend/get_user_data":
                .dictionary(["value": [
                    "panelOrder": ["energy", "lovelace"],
                    "hiddenPanels": ["map"],
                    FrontendDefaultPanelData.defaultPanelKey: "energy",
                ]])
            case "frontend/get_system_data":
                .dictionary(["value": [FrontendDefaultPanelData.defaultPanelKey: "lovelace"]])
            default:
                .empty
            }
            pending.completion(.success(data))
        }
    }

    @Test func loadsThePanelsUserAndPreferencesFromTheServer() async throws {
        try await withViewModel { context in
            context.viewModel.start()
            // A second start keeps the subscriptions it already has.
            context.viewModel.start()

            var answered = 0
            answerRequests(on: context.connection, from: &answered)

            // A core without `frontend/subscribe_user_data` gets the one-off fetch instead.
            for subscription in context.connection.pendingSubscriptions {
                switch subscription.request.type.command {
                case "frontend/subscribe_user_data":
                    subscription.initiated(.failure(.internal(debugDescription: "unknown_command")))
                case "persistent_notification/subscribe":
                    subscription.initiated(.success(.empty))
                    subscription.handler(subscription.cancellable, .dictionary([
                        "type": "current",
                        "notifications": ["first": [:], "second": [:]],
                    ]))
                default:
                    subscription.initiated(.success(.empty))
                }
            }
            let expectation1 = await waitUntil {
                answerRequests(on: context.connection, from: &answered)
                return context.viewModel.user?.name == "Jane"
                    && context.viewModel.mainItems.contains { $0.id == "energy" }
            }
            #expect(expectation1)
        }
    }

    @Test("The user's sidebar preferences arriving over the subscription hide and order the panels")
    func subscribedUserDataReordersThePanels() async throws {
        try await withViewModel { context in
            context.viewModel.start()
            var answered = 0
            let loaded = await waitUntil {
                answerRequests(on: context.connection, from: &answered)
                return context.viewModel.mainItems.contains { $0.id == "lovelace" }
            }
            #expect(loaded)
            let subscription = try #require(context.connection.pendingSubscriptions.first {
                $0.request.type.command == "frontend/subscribe_user_data"
                    && $0.request.data["key"] as? String == FrontendSidebarUserData.userDataKey
            })

            subscription.handler(subscription.cancellable, .dictionary([
                "value": ["panelOrder": ["energy"], "hiddenPanels": ["lovelace"]],
            ]))

            let hidden = await waitUntil { !context.viewModel.mainItems.contains { $0.id == "lovelace" } }
            #expect(hidden)
        }
    }

    @Test("What is followed is asked for again however long the connection was away")
    func subscriptionsOutliveALongDisconnect() async throws {
        try await withViewModel { context in
            context.viewModel.start()
            let commands = [
                "frontend/subscribe_user_data",
                "frontend/subscribe_system_data",
                "persistent_notification/subscribe",
            ]
            let followed = context.connection.pendingSubscriptions.map(\.request)
                .filter { commands.contains($0.type.command) }

            #expect(followed.count == 4)
            #expect(followed.allSatisfy { $0.shouldRetry && $0.retryDuration == nil })
        }
    }

    @Test("The page that is opened on follows a change made on another device")
    func subscribedDefaultPanelIsFollowed() async throws {
        try await withViewModel { context in
            context.viewModel.start()
            var answered = 0
            let loaded = await waitUntil {
                answerRequests(on: context.connection, from: &answered)
                return context.viewModel.mainItems.contains { $0.id == "energy" }
            }
            #expect(loaded)

            /// The page that is opened on can't be hidden.
            @MainActor func isDefault(_ id: String) -> Bool {
                guard let item = context.viewModel.mainItems.first(where: { $0.id == id }) else { return false }
                return !context.viewModel.canHide(item)
            }
            func send(_ defaultPanel: String?, to command: String) throws {
                let subscription = try #require(context.connection.pendingSubscriptions.first {
                    $0.request.type.command == command
                        && $0.request.data["key"] as? String == FrontendDefaultPanelData.dataKey
                })
                let value: [String: Any] = defaultPanel.map { [FrontendDefaultPanelData.defaultPanelKey: $0] } ?? [:]
                subscription.handler(subscription.cancellable, .dictionary(["value": value]))
            }

            try send("energy", to: "frontend/subscribe_system_data")
            let followsTheServer = await waitUntil { isDefault("energy") }
            #expect(followsTheServer)

            // The user's own choice goes first, until they take it back.
            try send("map", to: "frontend/subscribe_user_data")
            let followsTheUser = await waitUntil { isDefault("map") }
            #expect(followsTheUser)
            try send(nil, to: "frontend/subscribe_user_data")
            let followsTheServerAgain = await waitUntil { isDefault("energy") }
            #expect(followsTheServerAgain)
        }
    }

    @Test("Without a saved snapshot the sidebar starts from the panels stored for the server")
    func startsFromTheStoredPanels() async throws {
        let suiteName = "MacSidebarViewModelConnectionTests.storedPanels"
        let userDefaults = try #require(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        defer { userDefaults.removePersistentDomain(forName: suiteName) }
        let server = Server.loopback()
        try await SettingsTestDatabase.with({ db in
            try AppPanel(
                serverId: server.identifier.rawValue,
                title: "Wall",
                path: "wall",
                component: "lovelace",
                showInSidebar: true
            ).insert(db)
        }) { _ in
            let viewModel = MacSidebarViewModel(
                server: server,
                overlayState: WebFrontendOverlayState(),
                snapshotStore: MacSidebarSnapshotStore(userDefaults: userDefaults)
            )

            #expect(viewModel.mainItems.contains { $0.id == "wall" })
        }

        // Nothing stored to read leaves the sidebar empty until the server answers.
        userDefaults.removePersistentDomain(forName: suiteName)
        try await SettingsTestDatabase.withoutTables { _ in
            let viewModel = MacSidebarViewModel(
                server: server,
                overlayState: WebFrontendOverlayState(),
                snapshotStore: MacSidebarSnapshotStore(userDefaults: userDefaults)
            )

            #expect(!viewModel.mainItems.contains { $0.id == "wall" })
        }
    }

    @Test("A sidebar started before its API exists subscribes once the frontend connects")
    func startBeforeTheAPIExistsSubscribesOnConnect() async throws {
        let previousCachedApis = Current.cachedApis
        defer { Current.cachedApis = previousCachedApis }
        let suiteName = "MacSidebarViewModelConnectionTests.lateStart"
        let userDefaults = try #require(UserDefaults(suiteName: suiteName))
        userDefaults.removePersistentDomain(forName: suiteName)
        defer { userDefaults.removePersistentDomain(forName: suiteName) }

        let server = Server.fake { info in
            info.connection.set(address: nil, for: .internal)
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .remoteUI)
        }
        let overlayState = WebFrontendOverlayState()
        let viewModel = MacSidebarViewModel(
            server: server,
            overlayState: overlayState,
            snapshotStore: MacSidebarSnapshotStore(userDefaults: userDefaults)
        )
        let connection = HAMockConnection()
        defer {
            viewModel.stop()
            // The requests are never answered; left pending they would keep the connection and view model alive.
            connection.pendingRequests.removeAll()
            connection.pendingSubscriptions.removeAll()
        }

        viewModel.start()
        #expect(Current.api(for: server) == nil)

        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        server.update { info in
            info.connection.set(address: URL(string: "https://example.com"), for: .external)
        }
        Current.setCachedApi(api, for: server.identifier)
        overlayState.connectionState = .connected

        let subscribed = await waitUntil { !connection.pendingRequests.isEmpty }
        #expect(subscribed)

        // Neither the API connecting nor the frontend reconnecting doubles the subscriptions.
        let requestCount = connection.pendingRequests.count
        NotificationCenter.default.post(name: HomeAssistantAPI.didConnectNotification, object: nil)
        overlayState.connectionState = .loaded
        try await Task.sleep(for: .milliseconds(50))
        #expect(connection.pendingRequests.count == requestCount)
    }

    /// A cold launch with no web frontend, whose API connect failed because a newer sensor update replaced
    /// its own: neither the frontend nor the API says anything, only the connection does.
    @Test("The connection coming up alone is enough to subscribe a sidebar that started without an API")
    func subscribesWhenOnlyTheConnectionComesUp() async throws {
        let suiteName = "MacSidebarViewModelConnectionTests.connectionOnly"
        let previousCachedApis = Current.cachedApis
        defer { Current.cachedApis = previousCachedApis }
        let userDefaults = try #require(UserDefaults(suiteName: suiteName))
        defer { userDefaults.removePersistentDomain(forName: suiteName) }

        let server = Server.fake { info in
            info.connection.set(address: nil, for: .internal)
            info.connection.set(address: nil, for: .external)
            info.connection.set(address: nil, for: .remoteUI)
        }
        let viewModel = MacSidebarViewModel(
            server: server,
            overlayState: WebFrontendOverlayState(),
            snapshotStore: MacSidebarSnapshotStore(userDefaults: userDefaults)
        )
        let connection = HAMockConnection()
        defer {
            viewModel.stop()
            connection.pendingRequests.removeAll()
            connection.pendingSubscriptions.removeAll()
        }
        viewModel.start()
        #expect(Current.api(for: server) == nil)

        let api = HomeAssistantAPI(server: server)
        api.connection = connection
        server.update { info in
            info.connection.set(address: URL(string: "https://example.com"), for: .external)
        }
        Current.setCachedApi(api, for: server.identifier)
        NotificationCenter.default.post(name: HAConnectionState.didTransitionToStateNotification, object: connection)

        let subscribed = await waitUntil { !connection.pendingRequests.isEmpty }
        #expect(subscribed)
    }

    @Test("Notification changes apply in delivery order, so a dismissal is never outlived by its addition")
    func notificationChangesApplyInOrder() async throws {
        try await withViewModel { context in
            context.viewModel.start()
            let subscription = try #require(context.connection.pendingSubscriptions.first {
                $0.request.type.command == "persistent_notification/subscribe"
            })
            func send(_ type: String, _ ids: [String]) {
                subscription.handler(subscription.cancellable, .dictionary([
                    "type": type,
                    "notifications": Dictionary(uniqueKeysWithValues: ids.map { ($0, [String: Any]()) }),
                ]))
            }
            @MainActor func badge() -> Int? {
                context.viewModel.fixedItems.first { $0.kind == .notifications }?.badge
            }

            send("current", ["a", "b"])
            #expect(badge() == 2)
            send("added", ["c"])
            send("removed", ["c"])
            send("updated", ["a"])
            send("removed", ["a", "b"])
            #expect(badge() == 0)
            send("current", ["d"])
            #expect(badge() == 1)
            send("bogus", ["e"])
            #expect(badge() == 1)
        }
    }

    @Test("The notifications the badge counts are listed themselves, the newest first")
    func notificationsAreListedAsTheyComeAndGo() async throws {
        try await withViewModel { context in
            context.viewModel.start()
            let subscription = try #require(context.connection.pendingSubscriptions.first {
                $0.request.type.command == "persistent_notification/subscribe"
            })
            func send(_ type: String, _ notifications: [String: [String: Any]]) {
                subscription.handler(
                    subscription.cancellable,
                    .dictionary(["type": type, "notifications": notifications])
                )
            }
            func notification(_ id: String, hour: Int) -> [String: Any] {
                ["notification_id": id, "message": "Message \(id)", "created_at": "2026-12-17T0\(hour):00:00+00:00"]
            }

            #expect(context.viewModel.notifications.isEmpty)
            send("current", ["a": notification("a", hour: 8), "b": notification("b", hour: 9)])
            #expect(context.viewModel.notifications.map(\.id) == ["b", "a"])
            #expect(context.viewModel.notifications.first?.message == "Message b")
            send("removed", ["b": [:]])
            #expect(context.viewModel.notifications.map(\.id) == ["a"])
            send("current", [:])
            #expect(context.viewModel.notifications.isEmpty)
        }
    }

    @Test("A change delivered off the main thread still reaches the badge")
    func notificationChangesFromABackgroundThreadReachTheBadge() async throws {
        try await withViewModel { context in
            context.viewModel.start()
            let subscription = try #require(context.connection.pendingSubscriptions.first {
                $0.request.type.command == "persistent_notification/subscribe"
            })
            DispatchQueue.global().async {
                subscription.handler(subscription.cancellable, .dictionary([
                    "type": "current",
                    "notifications": ["a": [String: Any](), "b": [String: Any]()],
                ]))
            }
            let badged = await waitUntil {
                context.viewModel.fixedItems.first { $0.kind == .notifications }?.badge == 2
            }
            #expect(badged)
        }
    }

    @Test("A replaced API connection gets fresh subscriptions, so the badge follows the new one")
    func replacedConnectionResubscribes() async throws {
        try await withViewModel { context in
            context.viewModel.start()
            let firstCount = context.connection.pendingSubscriptions.count
            #expect(firstCount > 0)

            let replacement = HAMockConnection()
            defer {
                replacement.pendingRequests.removeAll()
                replacement.pendingSubscriptions.removeAll()
            }
            let api = try #require(Current.api(for: context.viewModel.server))
            api.connection = replacement
            NotificationCenter.default.post(name: HomeAssistantAPI.didConnectNotification, object: nil)

            let resubscribed = await waitUntil { replacement.pendingSubscriptions.count == firstCount }
            #expect(resubscribed)
            let previousCancelled = context.connection.pendingSubscriptions.allSatisfy(\.cancellable.wasCancelled)
            #expect(previousCancelled)

            NotificationCenter.default.post(name: HomeAssistantAPI.didConnectNotification, object: nil)
            try await Task.sleep(for: .milliseconds(50))
            #expect(replacement.pendingSubscriptions.count == firstCount)
        }
    }

    @Test func editsAreSavedBackToTheServer() async throws {
        try await withViewModel { context in
            context.viewModel.start()
            var answered = 0
            let expectation2 = await waitUntil {
                answerRequests(on: context.connection, from: &answered)
                return context.viewModel.mainItems.count > 1
            }
            #expect(expectation2)
            let sentBefore = context.connection.pendingRequests.count

            let ids = context.viewModel.mainItems.map(\.id)
            context.viewModel.reorderItems(to: Array(ids.reversed()))
            if let hideable = context.viewModel.mainItems.first(where: { context.viewModel.canHide($0) }) {
                context.viewModel.hide(itemId: hideable.id)
                context.viewModel.show(itemId: hideable.id)
            }
            context.viewModel.show(itemId: "not-hidden")
            context.viewModel.hide(itemId: "missing")

            let saves = context.connection.pendingRequests.dropFirst(sentBefore)
                .filter { $0.request.type.command == "frontend/set_user_data" }
            #expect(!saves.isEmpty)
            for save in saves {
                save.completion(.failure(.internal(debugDescription: "rejected")))
            }
        }
    }
}
