import HADashboardUIKit
import SwiftUI

extension DashboardPanelsHost {
    /// Reads one of the registries' answers and what it holds: `nil` when the server could not be
    /// asked.
    func config<Value>(_ request: ConfigServerRequest, _ read: (HADashboardValue) -> Value) async -> Value? {
        switch await config(request) {
        case let .success(value): read(value)
        case .failure: nil
        }
    }
}
