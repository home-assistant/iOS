@testable import HomeAssistant
@testable import Shared
import Testing

struct NativeHomeAdditionTests {
    @Test func theAdditionsAreTheFrontendsInItsOrder() {
        #expect(NativeHomeAddition.allCases.map(\.id) == ["device_or_integration", "automation", "area", "person"])
        #expect(NativeHomeAddition.allCases.map(\.title) == [
            L10n.NativeHome.Menu.Add.device,
            L10n.NativeHome.Menu.Add.automation,
            L10n.NativeHome.Menu.Add.area,
            L10n.NativeHome.Menu.Add.person,
        ])
        #expect(NativeHomeAddition.allCases.map(\.icon) == [.devicesIcon, .robotIcon, .sofaIcon, .accountIcon])
    }
}
