import HADevicePairing
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

@MainActor
@Suite(.sharedState)
struct AppleWatchSignInViewsTests {
    private let servers = ["Home", "Beach House"].map { name in
        Server.fake(identifier: .init(rawValue: name)) { $0.remoteName = name }
    }

    private func store(_ states: [String: String]) throws -> AppleWatchSignInStore {
        let defaults = try #require(UserDefaults(suiteName: "AppleWatchSignInViewsTests-\(UUID().uuidString)"))
        let store = AppleWatchSignInStore(defaults: defaults, isWatchAppInstalled: { true })
        store.update(from: [WatchContext.signIn.rawValue: states])
        return store
    }

    private func signIn(_ states: [String: String], servers: [Server]? = nil) async throws -> some View {
        let store = try store(states)
        let model = AppleWatchSignInModel(offer: WatchPairingReceiver().offer, store: store, askWatch: {
            [WatchContext.signIn.rawValue: states]
        })
        await model.checkWatch()
        return AppleWatchSignInView(
            model: model,
            servers: servers ?? self.servers,
            store: store
        )
    }

    @Test func announcement() {
        assertLightDarkSnapshots(of: AppleWatchSignInAnnouncementView(), drawHierarchyInKeyWindow: true)
    }

    @Test func noneSignedIn() async throws {
        let view = try await signIn(["Home": "iphone", "Beach House": "iphone"])
        assertLightDarkSnapshots(of: view, drawHierarchyInKeyWindow: true)
    }

    @Test func oneSignedIn() async throws {
        let view = try await signIn(["Home": "own", "Beach House": "iphone"])
        assertLightDarkSnapshots(of: view, drawHierarchyInKeyWindow: true)
    }

    @Test func allSignedIn() async throws {
        let view = try await signIn(["Home": "own", "Beach House": "own"])
        assertLightDarkSnapshots(of: view, drawHierarchyInKeyWindow: true)
    }

    @Test func waitingForTheWatch() async throws {
        let store = try store(["Home": "signed_out", "Beach House": "signed_out"])
        let states = ["Home": "signed_out", "Beach House": "signed_out"]
        let model = AppleWatchSignInModel(
            offer: WatchPairingReceiver().offer,
            store: store,
            waitForLogin: { _ in "code" },
            send: { _, _ in
                try await Task.sleep(for: .seconds(600))
                return .signedIn
            },
            askWatch: { [WatchContext.signIn.rawValue: states] }
        )
        await model.checkWatch()
        let server = Server.fake(identifier: "Home") {
            $0.connection.set(address: URL(string: "https://example.com"), for: .external)
        }
        let signIn = Task { await model.signIn(to: server) }
        defer { signIn.cancel() }
        while !model.isSending {
            await Task.yield()
        }
        assertLightDarkSnapshots(
            of: AppleWatchSignInView(model: model, servers: servers, store: store),
            drawHierarchyInKeyWindow: true
        )
    }

    @Test func withoutAServer() async throws {
        let view = try await signIn([:], servers: [])
        assertLightDarkSnapshots(of: view, drawHierarchyInKeyWindow: true)
    }

    /// The server picked in the settings can be signed in to again. The others are as they are.
    @Test func signingInAgain() async throws {
        let states = ["Home": "own", "Beach House": "own"]
        let store = try store(states)
        let model = AppleWatchSignInModel(
            offer: WatchPairingReceiver().offer,
            renewing: servers[0],
            store: store,
            askWatch: { [WatchContext.signIn.rawValue: states] }
        )
        await model.checkWatch()
        assertLightDarkSnapshots(
            of: AppleWatchSignInView(model: model, servers: servers, store: store),
            drawHierarchyInKeyWindow: true
        )
    }
}
