import Foundation
@testable import Shared
import Testing

struct WatchAuthTransportTests {
    private let request = URLRequest(url: URL(string: "http://192.168.1.2:8123/auth/token")!)

    private func answer(_ text: String) -> (Data, HTTPURLResponse) {
        (Data(text.utf8), HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!)
    }

    @Test func anAddressTheWatchMayUseTakesTheUsualWay() async throws {
        let transport = WatchAuthTransport(
            server: .fake(),
            isDirectAllowed: true,
            relay: { _, _, _ in Issue.record("Not on its own"); return nil },
            perform: { _, _, configuration in
                #expect(configuration.timeoutIntervalForRequest == WatchAuthTransport.timeout)
                return answer("performed")
            }
        )
        let (data, _) = try await transport.data(for: request)
        #expect(data == Data("performed".utf8))
    }

    @Test func anotherAddressOnlyGoesThroughTheIPhone() async throws {
        let transport = WatchAuthTransport(
            server: .fake(),
            isDirectAllowed: false,
            relay: { request, _, _ in
                #expect(request.value(forHTTPHeaderField: "User-Agent") == HomeAssistantAPI.userAgent)
                return answer("relayed")
            },
            perform: { _, _, _ in Issue.record("A token went out by itself"); return answer("") }
        )
        let (data, _) = try await transport.data(for: request)
        #expect(data == Data("relayed".utf8))
    }

    @Test func withoutTheIPhoneNothingIsSentToIt() async {
        let transport = WatchAuthTransport(
            server: .fake(),
            isDirectAllowed: false,
            relay: { _, _, _ in nil },
            perform: { _, _, _ in Issue.record("A token went out by itself"); return answer("") }
        )
        await #expect(throws: ServerConnectionError.self) { try await transport.data(for: request) }
    }
}
