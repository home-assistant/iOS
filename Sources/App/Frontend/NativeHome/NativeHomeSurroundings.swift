import HADashboardPanelsKit
import SwiftUI

/// What everything the native home draws is drawn inside: the dashboard context, the server's
/// theme, and the pages' words in the user's language.
struct NativeHomeSurroundings: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel

    func body(content: Content) -> some View {
        content
            .environmentObject(viewModel.context)
            .modifier(NativeHomeThemeModifier(viewModel: viewModel))
            .environment(\.dashboardPanelStrings, .app)
            // A dashboard's energy cards draw as the energy page does, from what it reads.
            .dashboardEnergyCards(host: viewModel)
            // A to-do item's editor and a calendar event's details and editor, as the pages draw them.
            .dashboardPanelsEditors()
    }
}
