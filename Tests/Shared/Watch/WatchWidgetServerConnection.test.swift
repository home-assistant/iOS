import Foundation
import HAAuthKit
@testable import Shared
import SharedTesting
import Testing

@Suite(.sharedState)
struct WatchWidgetServerConnectionTests {
    private let suiteName = "WatchWidgetServerConnectionTests-\(UUID().uuidString)"

    private func withDefaults(_ body: (UserDefaults) throws -> Void) throws {
        let defaults = try #require(UserDefaults(suiteName: suiteName))
        defer { defaults.removePersistentDomain(forName: suiteName) }
        try body(defaults)
    }

    private var connection: WatchWidgetServerConnection {
        WatchWidgetServerConnection(
            serverId: "server-1",
            baseURL: URL(string: "https://example.com:8123")!,
            clientCertLabel: "certificate",
            trustExceptions: [Data([1, 2, 3])]
        )
    }

    /// As versions that kept a copy of the tokens next to the address stored it.
    private var legacyData: Data {
        Data("""
        [{"serverId": "server-1", "baseURL": "https://example.com:8123", "token": "access", "expiration": 0,
        "refreshToken": "refresh", "clientID": "https://home-assistant.io/iOS", "clientCertLabel": "certificate",
        "trustExceptions": ["AQID"]}]
        """.utf8)
    }

    @Test func readsBackWhatWasWritten() throws {
        try withDefaults { defaults in
            #expect(WatchWidgetServerConnection.read(from: defaults).isEmpty)
            WatchWidgetServerConnection.write([connection], to: defaults)
            #expect(WatchWidgetServerConnection.read(from: defaults) == [connection])
        }
    }

    @Test func aLegacyValueIsReadUntilTheAppWritesItsOwn() throws {
        try withDefaults { defaults in
            defaults.set(legacyData, forKey: WatchWidgetServerConnection.legacyDefaultsKey)
            #expect(WatchWidgetServerConnection.read(from: defaults) == [connection])
            // Only the app writes, so that an old list never replaces a newer one.
            #expect(defaults.object(forKey: WatchWidgetServerConnection.defaultsKey) == nil)

            WatchWidgetServerConnection.write([], to: defaults)
            #expect(defaults.object(forKey: WatchWidgetServerConnection.legacyDefaultsKey) == nil)
            #expect(WatchWidgetServerConnection.read(from: defaults).isEmpty)
        }
    }

    @Test func unreadableValuesReadAsNone() throws {
        try withDefaults { defaults in
            defaults.set(Data("not json".utf8), forKey: WatchWidgetServerConnection.legacyDefaultsKey)
            #expect(WatchWidgetServerConnection.read(from: defaults).isEmpty)

            defaults.set(Data("not json".utf8), forKey: WatchWidgetServerConnection.defaultsKey)
            #expect(WatchWidgetServerConnection.read(from: defaults).isEmpty)
        }
    }

    @Test func withoutDefaultsThereIsNothing() {
        WatchWidgetServerConnection.write([connection], to: nil)
        #expect(WatchWidgetServerConnection.read(from: nil).isEmpty)
    }

    /// The server only renews a token for the client it was given to.
    @Test(arguments: [true, false]) func theClientIsTheOneTheAppSignsInAs(isDebug: Bool) {
        #expect(
            WatchWidgetServerConnection.clientID(isDebug: isDebug)
                == HAAuthClient.homeAssistant(isDebug: isDebug).clientID
        )
    }
}
