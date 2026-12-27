import Foundation
import HAAuthKit

/// Sends the watch's token requests the way it sends every other: through the iPhone when it is near,
/// and by itself otherwise.
struct WatchAuthTransport: HAAuthTransport, @unchecked Sendable {
    typealias Relay = (URLRequest, Server, TimeInterval) async throws -> (Data, HTTPURLResponse)?
    typealias Perform = (URLRequest, Server, URLSessionConfiguration) async throws -> (Data, HTTPURLResponse)

    /// Below what the iPhone waits for the watch to have signed in.
    static let timeout: TimeInterval = 20

    let server: Server
    /// Whether the address is one the watch may use by itself. One that is only good for the iPhone to put
    /// its own in place of is not, and a token must not go there.
    let isDirectAllowed: Bool
    var relay: Relay = {
        try await WatchRequestRelay.perform($0, server: $1, budget: $2, requiresPhoneAddress: true)
    }

    var perform: Perform = { try await ServerRequestPerformer.perform($0, server: $1, configuration: $2) }

    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        var request = request
        // Has the server's log name the watch, also when the iPhone passes the request on.
        request.setValue(HomeAssistantAPI.userAgent, forHTTPHeaderField: "User-Agent")
        guard isDirectAllowed else {
            guard let answer = try await relay(request, server, Self.timeout) else {
                throw ServerConnectionError.noActiveURL(server.info.name)
            }
            return answer
        }
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = Self.timeout
        configuration.timeoutIntervalForResource = Self.timeout
        return try await perform(request, server, configuration)
    }
}
