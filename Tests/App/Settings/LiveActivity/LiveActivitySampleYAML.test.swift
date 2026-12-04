#if os(iOS) && !targetEnvironment(macCatalyst)
import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

@MainActor
struct LiveActivitySampleYAMLTests {
    @available(iOS 17.2, *)
    @Test func everySampleYAMLBuildsTheStateItsStartButtonShows() throws {
        let view = LiveActivitySettingsView()
        for sample in view.staticSamples + view.animatedSamples {
            let payloads = Self.payloads(in: sample.yaml)
            try #require(payloads.count == sample.stages.count, "\(sample.id)")

            for (stage, payload) in zip(sample.stages, payloads) {
                let fromYAML = HandlerStartOrUpdateLiveActivity.contentState(from: payload)
                let fromStart = stage.contentState()

                #expect(fromYAML.message == fromStart.message, "\(sample.id)")
                #expect(fromYAML.title == sample.title, "\(sample.id)")
                #expect(fromYAML.criticalText == fromStart.criticalText, "\(sample.id)")
                #expect(fromYAML.progress == fromStart.progress, "\(sample.id)")
                #expect(fromYAML.progressMax == fromStart.progressMax, "\(sample.id)")
                #expect(fromYAML.chronometer == fromStart.chronometer, "\(sample.id)")
                #expect(fromYAML.chronometerStart == fromStart.chronometerStart, "\(sample.id)")
                #expect(fromYAML.icon == fromStart.icon, "\(sample.id)")
                #expect(fromYAML.color == fromStart.color, "\(sample.id)")
                #expect(fromYAML.backgroundColor == fromStart.backgroundColor, "\(sample.id)")
                #expect(fromYAML.textColor == fromStart.textColor, "\(sample.id)")
                #expect(fromYAML.progressBarColor == fromStart.progressBarColor, "\(sample.id)")
                #expect(fromYAML.progressBarDirection == fromStart.progressBarDirection, "\(sample.id)")
                #expect((fromYAML.timerStart == nil) == (fromStart.timerStart == nil), "\(sample.id)")
                if let yamlStart = fromYAML.timerStart, let startStart = fromStart.timerStart {
                    #expect(abs(yamlStart.timeIntervalSince(startStart)) < 2, "\(sample.id)")
                }
                #expect((fromYAML.countdownEnd == nil) == (fromStart.countdownEnd == nil), "\(sample.id)")
                if let yamlEnd = fromYAML.countdownEnd, let startEnd = fromStart.countdownEnd {
                    #expect(abs(yamlEnd.timeIntervalSince(startEnd)) < 2, "\(sample.id)")
                }
            }
        }
    }

    @available(iOS 17.2, *)
    @Test func workoutSampleIsATwentyMinuteCountdownWithAFillingBar() throws {
        let workout = try #require(LiveActivitySettingsView().staticSamples.first { $0.id == "workout" })
        let payload = try #require(Self.payloads(in: workout.yaml).first)
        let state = HandlerStartOrUpdateLiveActivity.contentState(from: payload)

        let end = try #require(state.countdownEnd)
        #expect(abs(end.timeIntervalSinceNow - 1200) < 2)
        #expect(state.chronometer == true)
        #expect(state.chronometerStart == nil)
        #expect(state.resolvedProgressBarDirection == .increasing)
        let start = try #require(state.timerStart)
        #expect(abs(start.timeIntervalSinceNow) < 2)
    }

    /// Reads the `notify` payloads out of a sample's YAML, in order, skipping the
    /// `clear_notification` step that ends a sample. The top-level `message` and `title` are merged
    /// into the nested `data`, the way the local push channel hands them to the handler.
    private static func payloads(in yaml: String) -> [[String: Any]] {
        var payloads: [[String: Any]] = []
        var current: [String: Any]?
        var outerIndent: Int?
        var innerIndent: Int?

        func finish() {
            if let payload = current, payload["message"] as? String != "clear_notification" {
                payloads.append(payload)
            }
            current = nil
        }

        for line in yaml.components(separatedBy: "\n") {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            let indent = line.prefix { $0 == " " }.count
            if trimmed.hasPrefix("action:") || trimmed.hasPrefix("- action:") {
                finish()
                current = [:]
                outerIndent = nil
                innerIndent = nil
                continue
            }
            guard current != nil, let colon = trimmed.firstIndex(of: ":") else { continue }
            let key = String(trimmed[..<colon])
            let rawValue = trimmed[trimmed.index(after: colon)...].trimmingCharacters(in: .whitespaces)
            if key == "data", rawValue.isEmpty {
                if outerIndent == nil { outerIndent = indent } else { innerIndent = indent }
                continue
            }
            guard let outer = outerIndent, indent == outer + 2 || indent == (innerIndent ?? -10) + 2 else {
                continue
            }
            current?[key] = value(rawValue)
        }
        finish()
        return payloads
    }

    private static func value(_ raw: String) -> Any {
        if raw == "\"{{ now().timestamp() | int }}\"" {
            return NSNumber(value: Int(Date().timeIntervalSince1970))
        }
        if raw.hasPrefix("\""), raw.hasSuffix("\""), raw.count >= 2 {
            return String(raw.dropFirst().dropLast())
        }
        if raw == "true" { return true }
        if raw == "false" { return false }
        if let number = Int(raw) { return NSNumber(value: number) }
        if let number = Double(raw) { return NSNumber(value: number) }
        return raw
    }
}
#endif
