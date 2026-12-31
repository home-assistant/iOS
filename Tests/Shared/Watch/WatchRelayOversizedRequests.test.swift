import Foundation
@testable import Shared
import Testing

struct WatchRelayOversizedRequestsTests {
    private let now = Date(timeIntervalSince1970: 1_785_232_800)

    private func payload(
        serverId: String = "server-1",
        path: String = "/api/states",
        method: String = "GET",
        stateEntityIds: [String]? = nil
    ) -> WatchHTTPRequestPayload {
        WatchHTTPRequestPayload(
            serverId: serverId,
            url: URL(string: "https://ha.example.com\(path)")!,
            method: method,
            headers: [:],
            body: nil,
            timeout: 10,
            stateEntityIds: stateEntityIds
        )
    }

    @Test func remembersARequestWhoseAnswerDidNotFit() {
        let requests = WatchRelayOversizedRequests()
        #expect(requests.contains(payload(), at: now) == false)

        requests.insert(payload(), at: now)

        #expect(requests.contains(payload(), at: now.addingTimeInterval(60)))
        #expect(requests.contains(payload(method: "get"), at: now))
    }

    @Test func forgetsItAfterAWhile() {
        let requests = WatchRelayOversizedRequests()
        requests.insert(payload(), at: now)

        let later = now.addingTimeInterval(WatchRelayOversizedRequests.memoryInterval)
        #expect(requests.contains(payload(), at: later) == false)
        #expect(requests.contains(payload(), at: now) == false)
    }

    @Test func tellsRequestsApart() {
        let requests = WatchRelayOversizedRequests()
        requests.insert(payload(), at: now)

        #expect(requests.contains(payload(serverId: "server-2"), at: now) == false)
        #expect(requests.contains(payload(path: "/api/states/light.kitchen"), at: now) == false)
        #expect(requests.contains(payload(method: "POST"), at: now) == false)
        #expect(requests.contains(payload(stateEntityIds: ["light.kitchen"]), at: now) == false)
    }

    @Test func aDigestThatDidNotFitIsRememberedForTheSameEntitiesAlone() {
        let requests = WatchRelayOversizedRequests()
        requests.insert(payload(stateEntityIds: ["light.kitchen", "light.hall"]), at: now)

        #expect(requests.contains(payload(stateEntityIds: ["light.hall", "light.kitchen"]), at: now))
        #expect(requests.contains(payload(stateEntityIds: ["light.hall"]), at: now) == false)
        #expect(requests.contains(payload(), at: now) == false)
    }

    @Test func rememberingAnotherRequestForgetsTheOnesThatAreOld() {
        let requests = WatchRelayOversizedRequests()
        requests.insert(payload(), at: now)

        let later = now.addingTimeInterval(WatchRelayOversizedRequests.memoryInterval)
        requests.insert(payload(serverId: "server-2"), at: later)

        #expect(requests.contains(payload(), at: now) == false)
        #expect(requests.contains(payload(serverId: "server-2"), at: later))
    }
}
