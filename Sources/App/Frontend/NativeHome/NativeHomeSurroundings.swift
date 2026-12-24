import HADashboardPanelsKit
import SwiftUI

/// What everything the native home draws is drawn inside: the dashboard context, the server's
/// theme, how a web page is framed, the pages' words in the user's language, and where a settings
/// page's rows lead.
struct NativeHomeSurroundings: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel

    func body(content: Content) -> some View {
        // Made once: this is read again every time the view model changes.
        let words = NativeHomeWords.current
        content
            .environmentObject(viewModel.context)
            .modifier(NativeHomeThemeModifier(viewModel: viewModel))
            .environment(\.dashboardWebFrame) { address in
                AnyView(viewModel.webFrame(for: .address(address)))
            }
            .environment(\.dashboardPanelStrings, words.panel)
            .environment(\.registriesStrings, words.registries)
            .environment(\.dashboardSystemPagesStrings, words.systemPages)
            .environment(\.dashboardsStrings, words.dashboards)
            .environment(\.dashboardAutomationsStrings, words.automations)
            .environment(\.dashboardVoiceStrings, words.voice)
            .environment(\.homeEditingStrings, words.homeEditing)
            // A dashboard's energy cards draw as the energy page does, from what it reads.
            .dashboardEnergyCards(host: viewModel)
            // A to-do item's editor and a calendar event's details and editor, as the pages draw them.
            .dashboardPanelsEditors()
            // A row that leads to a settings page (in the settings, or in an entity's details)
            // shows the page at its address, when the app draws it. The address is read in full:
            // a registries' page reads its ids and its query. The settings are an administrator's.
            .environment(\.dashboardConfigDestination, DashboardConfigDestination { path in
                guard viewModel.context.hass.user?.isAdmin == true else {
                    return nil
                }
                let components = viewModel.context.hass.components
                return NativeSettingsPage(address: path, loadedComponents: components).map { page in
                    AnyView(NativeSettingsPageView(viewModel: viewModel, page: page).nativeHomeEnvironment(viewModel))
                }
            })
    }
}
