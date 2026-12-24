import HADashboardPanelsKit
import Shared
import SwiftUI

/// The sheet something is added to Home Assistant in, over the page whose bar asked for it.
struct NativeHomeAdditionSheet: View {
    let viewModel: NativeHomeViewModel
    let addition: NativeHomeAddition

    var body: some View {
        switch addition {
        case .deviceOrIntegration:
            NavigationStack {
                DashboardAddIntegrationPage(host: viewModel, onFinish: viewModel.integrationSetupEnded)
            }
            .modifier(viewModel.surroundings())
        case .area:
            RegistriesAreaEditorSheet(host: viewModel, areaId: nil, onCreated: viewModel.sayAreaIsCreated)
        case .person:
            RegistriesPersonEditorSheet(host: viewModel, onDone: viewModel.sayPersonIsAdded)
        case .automation:
            // Its editor is a page, which the menu goes to.
            EmptyView()
        }
    }
}

#Preview {
    NativeHomeAdditionSheet(viewModel: NativeHomeViewModel(server: ServerFixture.standard), addition: .area)
}
