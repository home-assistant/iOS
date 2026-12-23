import Foundation
import HAKit
import Shared

extension HADashboardValue {
    /// Reads what the server replied to a WebSocket command.
    init(data: HAData) {
        switch data {
        case let .dictionary(dictionary):
            self.init(any: dictionary)
        case let .array(array):
            self = .array(array.map(HADashboardValue.init(data:)))
        case let .primitive(value):
            self.init(any: value)
        case .empty:
            self = .null
        }
    }
}
