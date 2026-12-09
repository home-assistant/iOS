@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// Onboarding sheets get a minimum size on Mac Catalyst, where a window can be made smaller than
/// their content; on iOS they keep the size of their content.
@MainActor
struct MacOnboardingSheetFrameTests {
    private func fittingSize() -> CGSize {
        let controller = UIHostingController(
            rootView: Text("Sheet").macOnboardingSheetFrame(minWidth: 500, minHeight: 400)
        )
        return controller.sizeThatFits(in: CGSize(width: 1000, height: 1000))
    }

    @Test func onMacTheSheetHasAMinimumSize() {
        let size = withCurrent(with(AppEnvironment.makeIsolated()) { $0.isCatalyst = true }) {
            fittingSize()
        }
        #expect(size.width >= 500)
        #expect(size.height >= 400)
    }

    @Test func oniOSTheSheetKeepsItsContentSize() {
        let size = withCurrent(with(AppEnvironment.makeIsolated()) { $0.isCatalyst = false }) {
            fittingSize()
        }
        #expect(size.width < 500)
        #expect(size.height < 400)
    }
}
