#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation
import SiriEvaluations
import XCTest

@available(iOS 27.3, *)
struct HomeAssistantSiriEvaluation: Evaluation {
    let name: String
    let dataset: SiriScenarioLoader

    var evaluators: Evaluators {
        SiriExpectationEvaluator()
    }

    func subject(from sample: SiriScenario) async throws -> SiriScenarioSubject {
        try await SiriEvaluationHome.requireOnlyEvaluationServer()
        await MainActor.run { XCUIDevice.shared.press(.home) }
        return try await SiriService.run(scenario: sample)
    }

    func aggregateMetrics(using aggregator: inout MetricsAggregator) {
        Self.computeSiriMetrics(into: &aggregator)
    }
}
#endif
