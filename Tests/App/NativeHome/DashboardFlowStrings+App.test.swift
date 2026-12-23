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
        #expect(strings.submit == L10n.NativeHome.Flow.submit)
        #expect(strings.addIntegration == L10n.NativeHome.Flow.addIntegration)
        #expect(String(format: strings.createdConfig, "Hue") == L10n.NativeHome.Flow.createdConfig("Hue"))
        #expect(strings.supportedBy("Nest", "Google") == L10n.NativeHome.Flow.supportedBy("Nest", "Google"))
        #expect(DashboardPanelStrings.app.flow.configure == L10n.NativeHome.Flow.configure)
    }

    @Test func theFormsWordsAreTheApps() {
        let strings = DashboardFormStrings.app
        #expect(strings.targetDevice == L10n.NativeHome.Form.targetDevice)
        #expect(String(format: strings.fieldUnavailable, "Upload") == L10n.NativeHome.Form.fieldUnavailable("Upload"))
        #expect(DashboardStrings.app.form.unknownItem == L10n.NativeHome.Form.unknownItem)
    }
}
