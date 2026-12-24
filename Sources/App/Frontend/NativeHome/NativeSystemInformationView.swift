import Shared
import SwiftUI

/// The system information at its address (`/config/repairs?dialog=system-health`): the repairs,
/// with the information in a sheet over them, as the frontend shows it in a dialog there. Closing
/// the sheet leaves the repairs.
struct NativeSystemInformationView: View {
    @ObservedObject var viewModel: NativeHomeViewModel
    // periphery:ignore - the sheet reads and writes it through its binding
    @State private var isShowingInformation = true

    var body: some View {
        NativeConfigPageView(viewModel: viewModel, page: .repairs)
            .sheet(isPresented: $isShowingInformation) {
                NavigationStack {
                    SystemPagesRouteView(route: .systemInformation, host: viewModel)
                }
                .nativeHomeEnvironment(viewModel)
            }
    }
}

#Preview {
    NavigationStack {
        NativeSystemInformationView(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
    }
}
