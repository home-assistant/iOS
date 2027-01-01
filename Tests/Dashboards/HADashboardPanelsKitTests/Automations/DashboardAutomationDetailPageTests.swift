import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import HAKit
import SwiftUI
import Testing
import UIKit

// swiftformat:disable hoistAwait hoistTry

/// An automation's details follow its entity: the page is drawn in a window, the state changes,
/// and what is on screen changes with it.
@MainActor
struct DashboardAutomationDetailPageTests {
    private static let entityId = "automation.morning_lights"

    private func entity(_ state: String) throws -> HAEntity {
        try #require(DashboardPreviewFixtures.entity(Self.entityId, state, [
            "friendly_name": "Morning lights", "id": "1700000000001", "mode": "single",
        ]))
    }

    private func states(_ entity: HAEntity) -> HACachedStates {
        HACachedStates(entitiesDictionary: [entity.entityId: entity])
    }

    private func enabledSwitch(in view: UIView) -> UISwitch? {
        if let found = view as? UISwitch {
            return found
        }
        return view.subviews.lazy.compactMap { enabledSwitch(in: $0) }.first
    }

    /// Lays the window out until what is asked for holds, for two seconds at most.
    private func settle(_ window: UIWindow, until isDone: () -> Bool) async {
        let deadline = Date().addingTimeInterval(2)
        repeat {
            try? await Task.sleep(for: .milliseconds(50))
            window.layoutIfNeeded()
        } while !isDone() && Date() < deadline
    }

    @Test func theEnabledSwitchFollowsTheEntitysState() async throws {
        let context = try DashboardContext(
            hass: DashboardConfigPreviewFixtures.hass,
            states: DashboardStateStore(entities: [entity("on")])
        )
        let host = DashboardPanelsPreviewHost(context: context)
        let page = NavigationStack {
            DashboardAutomationDetailPage(host: host, entityId: Self.entityId)
        }
        .environmentObject(context)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 874))
        window.rootViewController = UIHostingController(rootView: page)
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }

        await settle(window) { enabledSwitch(in: window) != nil }
        #expect(try #require(enabledSwitch(in: window)).isOn)

        try context.states.update(states(entity("off")))
        await settle(window) { enabledSwitch(in: window)?.isOn == false }
        #expect(try #require(enabledSwitch(in: window)).isOn == false)

        try context.states.update(states(entity("on")))
        await settle(window) { enabledSwitch(in: window)?.isOn == true }
        #expect(try #require(enabledSwitch(in: window)).isOn)
    }
}
