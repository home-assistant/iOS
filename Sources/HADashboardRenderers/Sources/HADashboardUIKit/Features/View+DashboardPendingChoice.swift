import SwiftUI

extension View {
    /// Lets go of a choice the entity does not take up: the server refused it, or nothing came of it. What
    /// the entity says shows again then.
    func dashboardPendingChoice(_ choice: Binding<(some Hashable)?>) -> some View {
        task(id: choice.wrappedValue) {
            guard choice.wrappedValue != nil else {
                return
            }
            try? await Task.sleep(for: .seconds(10))
            if !Task.isCancelled {
                choice.wrappedValue = nil
            }
        }
    }
}
