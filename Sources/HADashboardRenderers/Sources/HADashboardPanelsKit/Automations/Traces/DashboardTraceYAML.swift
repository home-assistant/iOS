import Foundation

/// A piece of a trace as the frontend's code editors show it: its YAML, without the line that
/// ends it (`dump(…).trimEnd()`).
enum DashboardTraceYAML {
    static func text(_ value: HADashboardValue) -> String {
        var text = AutomationYAML.string(from: value)
        while text.last?.isWhitespace == true {
            text.removeLast()
        }
        return text
    }
}
