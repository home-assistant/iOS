import Foundation
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// Native UI is only offered, and only on, once it was made visible.
@MainActor
@Suite(.isolatedEnvironment { $0.isTestFlight = true })
struct AppLabsFeatureTests {
    private let nativeHome = AppLabsFeature.nativeHome.rawValue
    private let visibility = AppLabsFeature.nativeHomeVisibilityId

    private func waitUntil(_ condition: () -> Bool) async -> Bool {
        let deadline = Date().addingTimeInterval(10)
        while !condition() {
            guard Date() < deadline else { return false }
            try? await Task.sleep(for: .milliseconds(10))
        }
        return true
    }

    @Test func nativeHomeIsNotOfferedUnlessVisible() {
        #expect(!AppLabsFeature.availableFeatures(in: []).contains(.nativeHome))
        #expect(!AppLabsFeature.availableFeatures(in: [nativeHome]).contains(.nativeHome))
        #expect(
            AppLabsFeature.availableFeatures(in: [visibility]).contains(.nativeHome)
                == AppLabsFeature.nativeHome.isAvailableOnThisDevice
        )
        #expect(AppLabsFeature.iosNativeTabBar.isVisible(in: []))
    }

    /// Whoever had it on before it was hidden is back on the frontend, without the tab bar it brought.
    @Test func nativeHomeLeftOnIsOffWhileHidden() {
        #expect(!AppLabsFeature.nativeHome.isEnabled(in: [nativeHome]))
        #expect(!AppLabsFeature.isNativeTabBarActive(in: [nativeHome]))
        #expect(
            AppLabsFeature.nativeHome.isEnabled(in: [nativeHome, visibility])
                == AppLabsFeature.nativeHome.isAvailableOnThisDevice
        )
    }

    @Test func nativeHomeStartsOffWheneverItIsShownOrHidden() async throws {
        let database = try SettingsTestDatabase.make()
        Current.database = { database }
        let appLabs = Current.appLabs
        appLabs.setEnabled(true, featureId: nativeHome)
        try await #require(waitUntil { appLabs.enabledFeatureIds == [nativeHome] })

        AppLabsFeature.toggleNativeHomeVisibility()
        await #expect(waitUntil { appLabs.enabledFeatureIds == [visibility] })

        appLabs.setEnabled(true, featureId: nativeHome)
        try await #require(waitUntil { appLabs.enabledFeatureIds == [nativeHome, visibility] })

        AppLabsFeature.toggleNativeHomeVisibility()
        await #expect(waitUntil { appLabs.enabledFeatureIds.isEmpty })
    }
}
