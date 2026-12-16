import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// Every tab has an overlay, and they say whether they cover the frontend in no particular order.
@MainActor
struct NativeHomeCoveringTests {
    @Test func theFrontendIsCoveredWhileAnyOverlayCoversIt() {
        let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
        let first = UUID()
        let second = UUID()
        #expect(!viewModel.isCoveringFrontend)

        viewModel.setCovering(true, by: first)
        #expect(viewModel.isCoveringFrontend)

        // Moving between two tabs that both draw natively: the new one may report before the old.
        viewModel.setCovering(true, by: second)
        viewModel.setCovering(false, by: first)
        #expect(viewModel.isCoveringFrontend)

        viewModel.setCovering(false, by: second)
        #expect(!viewModel.isCoveringFrontend)
    }

    @Test func theOldTabReportingLastDoesNotUncoverTheNewOne() {
        let viewModel = NativeHomeViewModel(server: ServerFixture.standard)
        let old = UUID()
        let new = UUID()
        viewModel.setCovering(true, by: old)

        viewModel.setCovering(false, by: old)
        viewModel.setCovering(true, by: new)
        viewModel.setCovering(false, by: old)

        #expect(viewModel.isCoveringFrontend)
    }
}
