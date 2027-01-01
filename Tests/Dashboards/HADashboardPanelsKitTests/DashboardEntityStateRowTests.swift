import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import HAKit
import SwiftUI
import Testing
import UIKit

/// An entity's row on a settings page (a scene's entities, a device's) follows the entity's state:
/// the row is drawn in a window, the state changes, and what is drawn changes with it.
@MainActor
struct DashboardEntityStateRowTests {
    private func states(_ state: String) throws -> HACachedStates {
        let entity = try #require(DashboardPreviewFixtures.entity("light.bed", state, ["friendly_name": "Bed light"]))
        return HACachedStates(entitiesDictionary: [entity.entityId: entity])
    }

    private func picture(of window: UIWindow) -> Data? {
        window.layoutIfNeeded()
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(bounds: window.bounds, format: format).image { context in
            window.layer.render(in: context.cgContext)
        }.pngData()
    }

    @Test func theRowSaysTheStateItsEntityIsInNow() async throws {
        let context = DashboardContext()
        try context.states.update(states("on"))
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 402, height: 200))
        window.rootViewController = UIHostingController(
            rootView: List {
                DashboardEntityStateRow(entityId: "light.bed")
            }
            .environmentObject(context)
        )
        window.isHidden = false
        defer {
            window.isHidden = true
            window.rootViewController = nil
        }
        try? await Task.sleep(for: .milliseconds(500))
        let on = try #require(picture(of: window))
        // Drawn again with nothing changed, it is the same picture: what differs below is the state.
        try? await Task.sleep(for: .milliseconds(300))
        #expect(picture(of: window) == on)

        try context.states.update(states("off"))
        let deadline = Date().addingTimeInterval(2)
        var off = picture(of: window)
        while off == on, Date() < deadline {
            try? await Task.sleep(for: .milliseconds(50))
            off = picture(of: window)
        }
        #expect(off != on)
    }
}
