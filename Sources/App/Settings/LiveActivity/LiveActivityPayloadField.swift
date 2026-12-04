import Foundation

struct LiveActivityPayloadField: Identifiable, Hashable {
    let name: String
    let key: String
    let valueType: String
    let placement: LiveActivityPayloadPlacement
    let summary: String
    let discussion: String
    let example: String

    var id: String { name }

    var declaration: String {
        switch placement {
        case .notification:
            "data:\n  \(key): \(valueType)"
        case .data:
            "data:\n  data:\n    \(key): \(valueType)"
        }
    }
}
