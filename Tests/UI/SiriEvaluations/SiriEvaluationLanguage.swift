#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation

@available(iOS 27.3, *)
enum SiriEvaluationLanguage: String {
    case english = "en"
    case portuguese = "pt-BR"

    static let current = SiriEvaluationLanguage(
        rawValue: ProcessInfo.processInfo.environment["SIRI_EVALUATIONS_LANGUAGE"] ?? ""
    ) ?? .english

    static func say(_ english: String, _ portuguese: String) -> String {
        switch current {
        case .english: english
        case .portuguese: portuguese
        }
    }
}
#endif
