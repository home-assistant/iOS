@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

@MainActor
struct NativeTabBarNewWindowButtonSnapshotTests {
    @Test func theButtonNamesWhatItDoes() {
        assertLightDarkSnapshots(
            of: List { NativeTabBarNewWindowButton {} },
            layout: .fixed(width: 300, height: 130)
        )
    }
}
