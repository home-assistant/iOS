import HADashboardPanelsKit
import SwiftUI

/// What everything the native home draws is drawn inside: the dashboard context, the server's
/// theme, how a web page is framed, the pages' words in the user's language, and where a settings
/// page's rows lead.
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
            // A row of a settings page leads to the page at its address, when the app draws it.
            .environment(\.dashboardConfigDestination, DashboardConfigDestination { path in
                NativeConfigPage(address: path).map { page in
                    AnyView(NativeConfigPageView(viewModel: viewModel, page: page).nativeHomeEnvironment(viewModel))
                }
            })
    }
}
