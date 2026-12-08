#if canImport(ActivityKit)
import Foundation
@testable import Shared
import Testing

/// The JSON ActivityKit and push-to-start payloads carry for the attributes and content state.
struct HALiveActivityAttributesCodingTests {
    @available(iOS 17.2, *)
    @Test func timerDatesRoundTripAsEpochSeconds() throws {
        let state = HALiveActivityAttributes.ContentState(
            message: "Timer",
            chronometer: true,
            countdownEnd: Date(timeIntervalSince1970: 2000),
            chronometerStart: Date(timeIntervalSince1970: 1000)
        )
        let json = try JSONSerialization.jsonObject(with: JSONEncoder().encode(state)) as? [String: Any]
        #expect(json?["countdown_end"] as? Double == 2000)
        #expect(json?["chronometer_start"] as? Double == 1000)

        let decoded = try JSONDecoder().decode(
            HALiveActivityAttributes.ContentState.self,
            from: JSONEncoder().encode(state)
        )
        #expect(decoded.countdownEnd == Date(timeIntervalSince1970: 2000))
        #expect(decoded.chronometerStart == Date(timeIntervalSince1970: 1000))
    }

    @available(iOS 17.2, *)
    @Test func fractionalProgressRoundsToTheNearestInteger() throws {
        let decoded = try JSONDecoder().decode(
            HALiveActivityAttributes.ContentState.self,
            from: Data(#"{"message": "Copying", "progress": 20.6, "progress_max": 99.2}"#.utf8)
        )
        #expect(decoded.progress == 21)
        #expect(decoded.progressMax == 99)
    }

    @available(iOS 17.2, *)
    @Test func anEmptyTitleFallsBackToTheDefault() throws {
        let decoded = try JSONDecoder().decode(
            HALiveActivityAttributes.self,
            from: JSONEncoder().encode(HALiveActivityAttributes(tag: "tag", title: ""))
        )
        #expect(decoded.tag == "tag")
        #expect(decoded.title == HALiveActivityAttributes.defaultTitle)
    }
}
#endif
