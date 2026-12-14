import Foundation
@testable import HomeAssistant
import Testing

/// Scenes are remembered so their scale factor can be adjusted on the Mac; elsewhere there is nothing to
/// swap, so recording is all that happens.
struct ScaleFactorMutatorTests {
    @Test func recordedScenesAreRemembered() {
        let first = "scale-factor-\(UUID().uuidString)"
        let second = "scale-factor-\(UUID().uuidString)"

        ScaleFactorMutator.record(sceneIdentifier: first)
        ScaleFactorMutator.record(sceneIdentifier: second)

        #expect(ScaleFactorMutator.sceneIdentifiers.isSuperset(of: [first, second]))
    }
}
