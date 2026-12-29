@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

struct LabsBadgeTests {
    @MainActor
    @Test func labsBadgeNextToAName() {
        assertLightDarkSnapshots(
            of: HStack {
                Text(verbatim: "Complications")
                LabsBadge()
            }
            .padding(),
            layout: .fixed(width: 390, height: 80)
        )
    }
}
