import HADashboardPanelsKit
import SwiftUI

extension View {
    /// Pushes the page of what was picked in "Add integration" while `destination` is set.
    func addIntegrationDestination(
        _ destination: Binding<AddIntegrationDestination?>,
        host: some DashboardIntegrationsHost,
        model: AddIntegrationModel,
        onFinish: @escaping (DataEntryFlowStep?) -> Void
    ) -> some View {
        navigationDestination(isPresented: Binding(
            get: { destination.wrappedValue != nil },
            set: { if !$0 { destination.wrappedValue = nil } }
        )) {
            if let opened = destination.wrappedValue {
                AddIntegrationDestinationView(host: host, model: model, destination: opened, onFinish: onFinish)
                    .modifier(host.surroundings())
            }
        }
    }
}
