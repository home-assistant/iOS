import Foundation
@testable import Shared
import Testing
@testable import TVApp

/// What the TV does with a press while the server is away.
@MainActor
struct TVHomeModelConnectionTests {
    private func model(_ monitor: NativeHomeConnectionMonitor, isConnected: Bool = false) throws -> TVHomeModel {
        let servers = try ServerManager(
            defaults: #require(UserDefaults(suiteName: "TVHomeModelConnectionTests-\(UUID().uuidString)")),
            makeTokenStore: { _ in HAInMemoryTokenStore() }
        )
        let server = servers.add(
            ServerInfo(name: "Demo", urls: [], clientID: "client"),
            token: HATokenInfo(accessToken: "", refreshToken: "", expiration: .distantFuture)
        )
        return TVHomeModel(server: server, monitor: monitor, isConnected: { isConnected })
    }

    /// It is not kept for when the server is back, when nobody expects it any more.
    @Test func aPressWhileTheServerIsAwayIsTurnedDown() throws {
        let model = try model(NativeHomeConnectionMonitor())
        model.context.perform(.toggle(entityId: "light.kitchen"))
        guard case let .failed(reason) = model.alert else {
            Issue.record("nothing was said")
            return
        }
        #expect(reason == L10n.NativeHome.Connection.disconnected("Demo"))
    }

    /// The pages say nothing for a moment after the connection is lost. A press in that moment would be
    /// kept, and carried out once the server is back.
    @Test func aPressIsTurnedDownBeforeThePagesSayTheServerIsAway() throws {
        let monitor = NativeHomeConnectionMonitor()
        let model = try model(monitor)
        monitor.update(isReady: true)
        #expect(model.connectionPhase == .ready)
        model.context.perform(.toggle(entityId: "light.kitchen"))
        #expect(model.alert != nil)
    }

    @Test func aPressWhileTheServerIsThereIsCarriedOut() throws {
        let model = try model(NativeHomeConnectionMonitor(), isConnected: true)
        model.context.perform(.toggle(entityId: "light.kitchen"))
        #expect(model.alert == nil)
    }

    @Test func whatIsDrawnIsOnlyCurrentWhileTheServerIsThere() throws {
        let monitor = NativeHomeConnectionMonitor()
        let model = try model(monitor)
        #expect(!model.isCurrent)
        monitor.update(isReady: true)
        #expect(model.connectionPhase == .ready)
        #expect(model.isCurrent)
    }

    /// There is no page to say it over before there is a home.
    @Test func nothingIsSaidOverAPageThatIsNotThere() throws {
        let model = try model(NativeHomeConnectionMonitor())
        #expect(model.connectionNotice == nil)
    }

    @Test func theThemeIsAsLightOrDarkAsTheTVIsToBe() throws {
        let model = try model(NativeHomeConnectionMonitor())
        #expect(model.theme.isDark)
        model.isDark = false
        #expect(!model.theme.isDark)
        model.isDark = true
        #expect(model.theme.isDark)
    }
}
