#if canImport(SiriEvaluations) && !targetEnvironment(macCatalyst)
import Foundation

struct SiriEvaluationServerMismatch: Error, CustomStringConvertible {
    let expected: String
    let found: [String]

    var description: String {
        let connected = found.isEmpty ? "none that offers an entity" : found.joined(separator: ", ")
        return "Siri evaluations perform real actions, so they only run while the app's one server is "
            + "\"\(expected)\". Servers found: \(connected)."
    }
}
#endif
