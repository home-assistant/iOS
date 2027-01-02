import Foundation

extension ServerActionProblem {
    /// What the actions tool says is wrong, which depends on how the action is being written.
    func text(isYAML: Bool, strings: DashboardSystemStrings) -> String {
        switch self {
        case .invalidYAML:
            strings.actionsInvalidYAML
        case .noAction:
            isYAML ? strings.actionsYAMLNoAction : strings.actionsNoAction
        case .invalidAction:
            isYAML ? strings.actionsYAMLInvalidAction : strings.actionsInvalidAction
        case .noTarget:
            isYAML ? strings.actionsYAMLNoTarget : strings.actionsNoTarget
        case let .missingField(key):
            isYAML ? strings.actionsYAMLMissingField(key) : strings.actionsMissingField(key)
        }
    }
}
