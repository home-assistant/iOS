@testable import Shared
import Testing

struct AppTriggerSourceTests {
    @Test func describesItselfByItsRawValue() {
        #expect(AppTriggerSource.allCases.map(\.description) == AppTriggerSource.allCases.map(\.rawValue))
        #expect(AppTriggerSource.CarPlay.description == "carPlay")
    }
}
