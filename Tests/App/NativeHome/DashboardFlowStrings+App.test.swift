import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// The flows' and forms' words are the app's, and those the pages fill in still take what they
/// are filled with.
///
/// `.isolatedEnvironment`: a test gives the app translations of its own.
@Suite(.isolatedEnvironment)
struct DashboardFlowStringsAppTests {
    @Test func theFlowsWordsAreTheApps() {
        let strings = DashboardFlowStrings.app
        #expect(strings.submit == FrontendStrings.uiCommonSubmit)
        #expect(strings.addIntegration == FrontendStrings.uiPanelConfigIntegrationsAddIntegration)
        #expect(
            String(format: strings.createdConfig, "Hue") == FrontendStrings
                .format(FrontendStrings.uiPanelConfigIntegrationsConfigFlowCreatedConfig, ["name": "Hue"])
        )
        #expect(DashboardPanelStrings.app.flow.configure == FrontendStrings.uiPanelConfigIntegrationsConfigure)
    }

    @Test func theFormsWordsAreTheApps() {
        let strings = DashboardFormStrings.app
        #expect(strings.targetDevice == FrontendStrings.uiComponentsTargetPickerTypeDevice)
        #expect(String(format: strings.fieldUnavailable, "Upload") == L10n.NativeHome.Form.fieldUnavailable("Upload"))
        #expect(DashboardStrings.app.form.unknownItem == FrontendStrings.uiComponentsComboBoxUnknownItem)
    }

    /// In English they are what the form starts with, which would hide one that was left out.
    @Test func thePlacesWordsAreTranslated() {
        Current.localized = LocalizedManager()
        Current.localized.add { request in
            request.table == "Frontend" ? "[\(request.key)]" : nil
        }
        let strings = DashboardFormStrings.app
        #expect([strings.latitude, strings.longitude, strings.radius, strings.meters] == [
            "[ui::panel::config::zone::detail::latitude]",
            "[ui::panel::config::zone::detail::longitude]",
            "[ui::panel::config::zone::detail::radius]",
            "[ui::panel::config::core::section::core::core_config::elevation_meters]",
        ])
    }
}
