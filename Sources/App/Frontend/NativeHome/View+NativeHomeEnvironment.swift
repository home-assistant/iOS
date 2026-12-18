import Shared
import SwiftUI

extension View {
    /// Gives a native dashboard what it draws from: its context, and the web view for the pages
    /// its cards frame.
    func nativeHomeEnvironment(_ viewModel: NativeHomeViewModel) -> some View {
        environmentObject(viewModel.context)
            .modifier(NativeHomeThemeModifier(viewModel: viewModel))
            .environment(\.dashboardWebFrame) { address in
                AnyView(viewModel.webFrame(for: .address(address)))
            }
    }
}
