import Foundation
import GRDB
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

@Suite(.sharedState)
@MainActor
struct AppleWatchServerViewsTests {
    private let servers = ["Home", "Beach House", "Cabin", "Office"].map { name in
        Server.fake(identifier: .init(rawValue: name)) { $0.remoteName = name }
    }

    private let signIn: AppleWatchSignInStore

    init() throws {
        let database = try DatabaseQueue()
        try WatchServerSettingsTable().createIfNeeded(database: database)
        Current.database = { database }
        Current.isTestFlight = true
        let defaults = try #require(UserDefaults(suiteName: "AppleWatchServerViewsTests-\(UUID().uuidString)"))
        self.signIn = AppleWatchSignInStore(defaults: defaults, isWatchAppInstalled: { true })
        signIn.update(from: [WatchContext.signIn.rawValue: [
            "Home": "own", "Beach House": "iphone", "Cabin": "own", "Office": "signed_out",
        ]])
        try WatchServerSettings(serverId: "Cabin", isShown: false).save()
    }

    private func page(_ index: Int) -> some View {
        NavigationStack {
            AppleWatchServerView(server: servers[index], signIn: signIn, settings: AppleWatchServerSettingsStore())
        }
    }

    @Test func watchServersInSettings() {
        assertLightDarkSnapshots(
            of: NavigationStack {
                List {
                    AppleWatchServersSection(
                        signIn: signIn,
                        settings: AppleWatchServerSettingsStore(),
                        servers: servers
                    )
                }
            },
            drawHierarchyInKeyWindow: true
        )
    }

    @Test func watchServerSignedIn() {
        assertLightDarkSnapshots(of: page(0), drawHierarchyInKeyWindow: true)
    }

    @Test func watchServerHidden() {
        assertLightDarkSnapshots(of: page(2), drawHierarchyInKeyWindow: true)
    }

    @Test func watchServerNotSignedIn() {
        assertLightDarkSnapshots(of: page(3), drawHierarchyInKeyWindow: true)
    }

    /// Signing in begins with the code the watch shows.
    @Test(arguments: [0, 3])
    func theButtonOpensTheScanner(index: Int) async {
        let screen = await SwiftUIScreenDriver.show(AppleWatchServerView(
            server: servers[index],
            signIn: signIn,
            settings: AppleWatchServerSettingsStore()
        ))
        defer { screen.close() }
        #expect(screen.presented == nil)
        await screen.tapRow(IndexPath(item: 1, section: 0))
        await screen.waitUntil { screen.presented != nil }
        #expect(screen.presented != nil)
        screen.presented?.dismiss(animated: false)
    }

    /// The switches as a person uses them: the second goes away with the first.
    @Test func theSwitchesChangeTheSettings() async throws {
        let home = servers[0]
        try await WatchMirrorPushCoordinator.$scheduleOverride.withValue({ _ in }) {
            let settings = AppleWatchServerSettingsStore()
            let screen = await SwiftUIScreenDriver.show(
                AppleWatchServerView(server: home, signIn: signIn, settings: settings)
            )
            defer { screen.close() }
            #expect(screen.rowCount(inSection: 1) == 2)
            await screen.toggleSwitches()
            await screen.waitUntil { !settings.settings(for: home).isShown }
            #expect(WatchServerSettings.hiddenServerIds() == ["Home", "Cabin"])
            await screen.waitUntil { screen.rowCount(inSection: 1) == 1 }
            #expect(screen.rowCount(inSection: 1) == 1)
        }
    }

    @Test func outsideTestFlightThereIsNoHomeToSwitch() async {
        Current.isTestFlight = false
        let screen = await SwiftUIScreenDriver.show(
            AppleWatchServerView(server: servers[0], signIn: signIn, settings: AppleWatchServerSettingsStore())
        )
        defer { screen.close() }
        #expect(screen.rowCount(inSection: 1) == 1)
    }

    /// A watch app from before it had a sign-in of its own reads none of this.
    @Test func anOldWatchAppHasNoServersToSet() async throws {
        let defaults = try #require(UserDefaults(suiteName: "AppleWatchServerViewsTests-\(UUID().uuidString)"))
        let old = AppleWatchSignInStore(defaults: defaults, isWatchAppInstalled: { true })
        let settings = AppleWatchServerSettingsStore()
        let screen = await SwiftUIScreenDriver.show(List {
            AppleWatchServersSection(signIn: old, settings: settings, servers: servers)
        })
        defer { screen.close() }
        #expect(screen.sectionCount == 0)
    }
}
