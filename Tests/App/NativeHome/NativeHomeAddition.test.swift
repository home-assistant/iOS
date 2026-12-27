@testable import HomeAssistant
@testable import Shared
import Testing

struct NativeHomeAdditionTests {
    @Test func theAdditionsAreTheFrontendsInItsOrder() {
        #expect(NativeHomeAddition.allCases.map(\.id) == ["device_or_integration", "automation", "area", "person"])
        #expect(NativeHomeAddition.allCases.map(\.title) == [
            FrontendStrings.uiPanelLovelaceMenuAddDeviceOrIntegration,
            FrontendStrings.uiPanelLovelaceMenuCreateAutomation,
            FrontendStrings.uiPanelLovelaceMenuCreateArea,
            FrontendStrings.uiPanelLovelaceMenuAddPerson,
        ])
        #expect(NativeHomeAddition.allCases.map(\.icon) == [.devicesIcon, .robotIcon, .sofaIcon, .accountIcon])
    }
}
