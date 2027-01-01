import HADashboardPanelsKit
import HADesignSystemKit
import SwiftUI

/// What everything the native home draws is drawn inside: the dashboard context, the server's
/// theme, how a web page is framed, the pages' words in the user's language, and where a settings
/// page's rows lead.
struct NativeHomeSurroundings: ViewModifier {
    @ObservedObject var viewModel: NativeHomeViewModel
    @ObservedObject private var configuration: NativeHomeConfiguration

    init(viewModel: NativeHomeViewModel, configuration: NativeHomeConfiguration = .shared) {
        self.viewModel = viewModel
        self.configuration = configuration
    }

    func body(content: Content) -> some View {
        // Made once: this is read again every time the view model changes.
        let words = NativeHomeWords.current
        content
            .environmentObject(viewModel.context)
            .modifier(NativeHomeThemeModifier(viewModel: viewModel))
            // The theme's color is for controls, not for the spinners.
            .haSystemSpinners()
            .haSoftTopEdge()
            // The frontend's fields, sliders and switches, or the system's.
            .haComponentStyle(configuration.componentStyle)
            .environment(\.dashboardWebFrame) { address in
                AnyView(viewModel.webFrame(for: .address(address)))
            }
            // An integration's icon comes from the server, which has the custom ones too.
            .environment(\.dashboardBrandIcons, viewModel.brandIcons)
            .environment(\.dashboardPanelStrings, words.panel)
            .environment(\.registriesStrings, words.registries)
            .environment(\.dashboardSystemPagesStrings, words.systemPages)
            .environment(\.dashboardsStrings, words.dashboards)
            .environment(\.dashboardAutomationsStrings, words.automations)
            // The look of the automation editor the experiment's configuration asks for.
            .environment(\.dashboardAutomationEditorStyle, configuration.automationEditorStyle.dashboardStyle)
            .environment(\.dashboardAutomationEditor, automationEditor)
            .environment(\.dashboardVoiceStrings, words.voice)
            .environment(\.dashboardAppsStrings, words.apps)
            .environment(\.dashboardMarketplaceStrings, viewModel.marketplaceWords.current)
            .environment(\.homeEditingStrings, words.homeEditing)
            // What the integrations' panels add to an integration's page and to a device's: the way
            // to the panel, "Add device", and what Zigbee, Z-Wave, Matter and MQTT say of a device.
            .environment(\.dashboardIntegrationElements, .integrations(host: viewModel))
            // "Add integration", which the integrations' and the devices' pages open.
            .environment(\.dashboardAddIntegration, DashboardAddIntegrationAction { start, isPushed, onFinish in
                AnyView(AddIntegrationPage(host: viewModel, start: start, isPushed: isPushed, onFinish: onFinish))
            })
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

    /// Opens an automation's editor over the whole screen from a page that would push it, inside a
    /// sheet as well. From inside an editor there is none: a second one would take the place of the
    /// first, and of what was changed in it, so it is pushed. The settings are an administrator's.
    private var automationEditor: DashboardAutomationEditorAction? {
        guard viewModel.router.editor == nil, viewModel.context.hass.user?.isAdmin == true else {
            return nil
        }
        return DashboardAutomationEditorAction { route, initialConfig in
            viewModel.router.openEditor(route, initialConfig: initialConfig)
        }
    }
}
