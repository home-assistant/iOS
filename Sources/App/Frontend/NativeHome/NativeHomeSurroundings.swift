import HADashboardPanelsKit
import SwiftUI

/// What everything the native home draws is drawn inside: the dashboard context, the server's
/// theme, how a web page is framed, and the pages' words in the user's language.
struct NativeHomeSurroundings: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel

    func body(content: Content) -> some View {
        content
            .environmentObject(viewModel.context)
            .modifier(NativeHomeThemeModifier(viewModel: viewModel))
            .environment(\.dashboardWebFrame) { address in
                AnyView(viewModel.webFrame(for: .address(address)))
            }
            .environment(\.dashboardPanelStrings, .app)
    }
}
