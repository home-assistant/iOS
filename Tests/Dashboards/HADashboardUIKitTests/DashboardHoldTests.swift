import Foundation
@testable import HADashboardUIKit
import HAKit
import Testing

/// What holding a card does, and which entities' details keep favourites in their menu.
@MainActor
struct DashboardHoldTests {
    @Test func aConfiguredHoldReplacesTheCardsOwnMenu() {
        #expect(DashboardHold(configured: nil, hasFeatures: false) == .menu)
        // A hold on a card with controls is the start of a drag on one of them.
        #expect(DashboardHold(configured: nil, hasFeatures: true) == .nothing)
        #expect(DashboardHold(configured: .toggle, hasFeatures: false) == .action(.toggle))
        #expect(DashboardHold(configured: .toggle, hasFeatures: true) == .action(.toggle))
        // `action: none` is a word on it too: no action, and no menu either.
        #expect(DashboardHold(configured: HADashboardAction.none, hasFeatures: false) == .nothing)
    }

    @Test func holdingRunsWhatTheConfigurationGivesAHoldToDo() {
        let context = DashboardContext()
        var requests: [DashboardActionRequest] = []
        context.perform = { requests.append($0) }

        // Nothing configured, or `none`: the hold is left to whatever is under the finger.
        #expect(context.hold(nil) == nil)
        #expect(context.hold(HADashboardAction.none, entityId: "light.a") == nil)

        context.hold(.toggle, entityId: "light.a")?()
        context.hold(.navigate(path: "/lovelace/garden", replace: false))?()
        #expect(requests == [.toggle(entityId: "light.a"), .navigate(path: "/lovelace/garden")])
    }

    @Test func aLightWithColoursACoverAndAValveWithPositionsKeepFavourites() {
        let entity: (String, [String: Any]) -> HAEntity? = { entityId, attributes in
            DashboardPreviewFixtures.entity(entityId, "on", attributes)
        }
        let expectations: [(String, [String: Any], Bool)] = [
            ("light.a", ["supported_color_modes": ["hs"]], true),
            ("light.b", ["supported_color_modes": ["color_temp"]], true),
            ("light.c", ["supported_color_modes": ["brightness"]], false),
            ("cover.a", ["supported_features": 4], true),
            ("cover.b", ["supported_features": 3], false),
            ("valve.a", ["supported_features": 4], true),
            ("switch.a", [:], false),
        ]
        for (entityId, attributes, expected) in expectations {
            guard let entity = entity(entityId, attributes) else {
                Issue.record("\(entityId) could not be made")
                continue
            }
            #expect(DashboardMoreInfoMenu.hasFavorites(entity) == expected, "\(entityId)")
        }
    }
}
