@testable import HADashboardUIKit
import SwiftUI
import Testing
import UIKit

/// The colours a dashboard's configuration names: the frontend's `computeCssColor`.
/// On the main actor: a SwiftUI colour is turned into a UIKit one there, and from another thread the
/// conversion waits for it, which the test runner can keep busy.
@MainActor
struct DashboardColorTests {
    /// Whether two colours are the same in light and in dark.
    private func isSame(_ lhs: Color?, _ rhs: Color) -> Bool {
        guard let lhs else {
            return false
        }
        return [UIUserInterfaceStyle.light, .dark].allSatisfy { style in
            let traits = UITraitCollection(userInterfaceStyle: style)
            return UIColor(lhs).resolvedColor(with: traits) == UIColor(rhs).resolvedColor(with: traits)
        }
    }

    @Test func aThemeColourIsItsVariable() {
        #expect(isSame(DashboardColor.color(named: "red"), FrontendColors.redColor.color))
        #expect(isSame(DashboardColor.color(named: "deep-orange"), FrontendColors.deepOrangeColor.color))
        #expect(isSame(DashboardColor.color(named: "primary"), .haPrimary))
        #expect(isSame(DashboardColor.color(named: "accent"), FrontendColors.accentColor.color))
        #expect(!isSame(DashboardColor.color(named: "red"), FrontendColors.deepOrangeColor.color))
    }

    @Test func aHexColourIsReadAsItIs() {
        #expect(isSame(DashboardColor.color(named: "#ff0000"), Color(red: 1, green: 0, blue: 0)))
    }

    @Test func theStatesOwnColourOrNoneOrNothingIsNoColour() {
        #expect(DashboardColor.color(named: "state") == nil)
        #expect(DashboardColor.color(named: "none") == nil)
        #expect(DashboardColor.color(named: "") == nil)
        #expect(DashboardColor.color(named: nil) == nil)
        #expect(DashboardColor.color(named: "not-a-colour") == nil)
    }
}
