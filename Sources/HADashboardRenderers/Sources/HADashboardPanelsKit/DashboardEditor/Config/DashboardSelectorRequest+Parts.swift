import HADashboardRuntimeKit
import HADashboardUIKit
import SwiftUI

extension DashboardSelectorRequest {
    /// The value as a list, which is written whole.
    @MainActor
    var list: Binding<[HADashboardValue]> {
        let value = $value
        return Binding(
            get: { value.wrappedValue?.arrayValue ?? [] },
            set: { value.wrappedValue = .array($0) }
        )
    }

    /// The value as something with a configuration of its own, which is empty until it is written.
    @MainActor
    var object: Binding<HADashboardValue> {
        let value = $value
        return Binding(
            get: { value.wrappedValue ?? .object([:]) },
            set: { value.wrappedValue = $0 }
        )
    }
}
