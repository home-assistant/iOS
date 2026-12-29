import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The flows' and forms' words are the app's, and those the pages fill in still take what they
/// are filled with.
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
        // Said in the user's language too: not the English the form starts with.
        #expect([strings.latitude, strings.longitude, strings.radius, strings.meters] == [
            FrontendStrings.uiPanelConfigZoneDetailLatitude, FrontendStrings.uiPanelConfigZoneDetailLongitude,
            FrontendStrings.uiPanelConfigZoneDetailRadius,
            FrontendStrings.uiPanelConfigCoreSectionCoreCoreConfigElevationMeters,
        ])
        #expect(DashboardStrings.app.form.unknownItem == FrontendStrings.uiComponentsComboBoxUnknownItem)
    }
}
