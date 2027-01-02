import Foundation
@testable import Shared
import SharedTesting
import Testing

struct SharedStateLeftoverAPIsTests {
    private final class Leftover: @unchecked Sendable {
        var api: HomeAssistantAPI?
        var container: SensorContainer?
        var wasRegistered = false
    }

    @Test func anAPIThatOutlivesItsTestStopsHearingTheSensors() async throws {
        let leftover = Leftover()
        let test = try #require(Test.current)
        let trait: SharedStateTrait = .sharedState

        try await trait.provideScope(for: test, testCase: nil) {
            let api = HomeAssistantAPI(server: .fake())
            leftover.api = api
            leftover.container = Current.sensors
            leftover.wasRegistered = Current.sensors.currentObservers().contains { $0 === api }
        }

        let api = try #require(leftover.api)
        let container = try #require(leftover.container)
        #expect(leftover.wasRegistered)
        #expect(!container.currentObservers().contains { $0 === api })
    }
}
