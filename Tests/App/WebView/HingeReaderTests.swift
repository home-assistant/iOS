@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

@MainActor
@Suite(.sharedState)
struct HingeReaderTests {
    private final class FakeHinge: NSObject {
        @objc let angle: CGFloat = .pi
        @objc let status = 3
    }

    private final class FakeUpdate: NSObject {
        @objc let hinge = FakeHinge()
    }

    /// Reports an open hinge as soon as it is in a view, as the system's interaction does.
    @objc(HAFakeReportingHingeInteraction)
    private final class FakeReportingInteraction: NSObject, UIInteraction {
        private let updateHandler: (NSObject, NSObject) -> Void
        private(set) weak var view: UIView?

        @objc init(updateHandler: @escaping (NSObject, NSObject) -> Void) {
            self.updateHandler = updateHandler
        }

        func willMove(to view: UIView?) {}

        func didMove(to view: UIView?) {
            self.view = view
            guard view != nil else { return }
            updateHandler(self, FakeUpdate())
        }
    }

    private func showReader(isSupported: Bool) async -> HingeObserver {
        let previous = Current.hinge
        let observer = HingeObserver(isSupported: isSupported)
        Current.hinge = observer
        defer { Current.hinge = previous }
        let driver = await SwiftUIScreenDriver.show(
            Color.clear.background(HingeReader(interactionClassName: "HAFakeReportingHingeInteraction")),
            size: CGSize(width: 390, height: 844),
            inNavigationStack: false
        )
        driver.close()
        return observer
    }

    @Test("What the hinge reports reaches the sensors' observer")
    func reportsTheHinge() async {
        let observer = await showReader(isSupported: true)
        #expect(observer.hasHinge)
        #expect(observer.state?.status == .fullyOpen)
    }

    @Test("Nothing is observed where the system has no hinge support")
    func unsupportedSystem() async {
        let observer = await showReader(isSupported: false)
        #expect(!observer.hasReceivedUpdate)
    }
}
