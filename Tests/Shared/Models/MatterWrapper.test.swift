#if canImport(HomeKit) && canImport(Matter)
import Foundation
import HomeKit
@testable import Shared
import SharedTesting
import Testing

/// `MatterWrapper` state that does not go through the system's Matter or Home sheets (the sharing
/// payloads are covered by `MatterWrapperShareTests`).
@Suite(.isolatedEnvironment)
struct MatterWrapperTests {
    @Test func theLastCommissioningServerIsRemembered() throws {
        let suiteName = "matter-wrapper-\(UUID().uuidString)"
        let prefs = try #require(UserDefaults(suiteName: suiteName))
        defer { prefs.removePersistentDomain(forName: suiteName) }
        Current.settingsStore = SettingsStore(prefs: prefs)
        let matter = MatterWrapper()

        #expect(matter.lastCommissionServerIdentifier == nil)
        matter.lastCommissionServerIdentifier = .init(rawValue: "server")
        #expect(matter.lastCommissionServerIdentifier?.rawValue == "server")
        matter.lastCommissionServerIdentifier = nil
        #expect(matter.lastCommissionServerIdentifier == nil)
    }

    @available(iOS 27, *)
    @Test func sharingFollowsWhatHomeKitSupports() {
        #expect(MatterWrapper().canShareDevice == HMAccessorySetupManager.isSupported)
    }
}
#endif
