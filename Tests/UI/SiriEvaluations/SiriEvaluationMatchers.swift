#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import AppIntentsTesting
import Foundation
import SiriEvaluations

@available(iOS 27.3, *)
enum SiriEvaluationMatchers {
    static let on = enumCase("on")
    static let off = enumCase("off")
    static let open = enumCase("open")
    static let close = enumCase("close")

    static func enumCase(_ rawValue: String) -> PredicateExpectation {
        .matches(#Predicate<AnyAppEnum> { $0.rawValue == rawValue }, requirement: "is \(rawValue)")
    }

    static func mentions(_ word: String) -> PrimitiveExpectation {
        .contains(regex: "(?i)" + NSRegularExpression.escapedPattern(for: word))
    }

    static func whole(_ number: Int) -> PredicateExpectation {
        .matches(#Predicate<Int> { $0 == number }, requirement: "equals \(number)")
    }

    static func degrees(_ number: Double) -> PredicateExpectation {
        .matches(#Predicate<Double> { $0 == number }, requirement: "equals \(number)")
    }
}
#endif
