import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// Ports `test/data/home_shortcuts.test.ts` (`resolveShortcutItems`).
struct HomeShortcutItemTests {
    private let defaults = HomeShortcutItem.defaultSummaryKeys
        .map { HomeShortcutItem.summary(key: $0, isHidden: false) }

    @Test func theDefaultsAreTheFrontendsOrder() {
        #expect(HomeShortcutItem.defaultSummaryKeys == [
            "light", "climate", "security", "media_players", "maintenance", "weather", "energy",
        ])
    }

    @Test func nothingSavedGivesTheDefaults() {
        #expect(HomeShortcutItem.resolve(nil) == defaults)
        #expect(HomeShortcutItem.resolve([]) == defaults)
    }

    @Test func unseenSummariesAreAppendedAfterTheSavedList() {
        let resolved = HomeShortcutItem.resolve([
            ["type": "custom", "path": "/garden"],
            ["type": "summary", "key": "climate"],
        ])
        #expect(resolved[0] == .custom(path: "/garden", label: nil, icon: nil, color: nil))
        #expect(resolved[1] == .summary(key: "climate", isHidden: false))
        #expect(Array(resolved.dropFirst(2)) == defaults.filter { $0 != .summary(key: "climate", isHidden: false) })
    }

    @Test func hiddenFlagsOfSavedSummariesStay() {
        let resolved = HomeShortcutItem.resolve([["type": "summary", "key": "light", "hidden": true]])
        #expect(resolved[0] == .summary(key: "light", isHidden: true))
    }

    @Test func duplicateSummariesAreIgnored() {
        let resolved = HomeShortcutItem.resolve([
            ["type": "summary", "key": "light"],
            ["type": "summary", "key": "light", "hidden": true],
        ])
        let lights = resolved.filter {
            if case .summary(key: "light", isHidden: _) = $0 {
                return true
            }
            return false
        }
        #expect(lights == [.summary(key: "light", isHidden: false)])
    }

    @Test func aSummaryPlacedByTheUserIsNotAppendedAgain() {
        let saved = HADashboardValue.array(HomeShortcutItem.defaultSummaryKeys.map { [
            "type": "summary",
            "key": .string($0),
        ] })
        #expect(HomeShortcutItem.resolve(saved) == defaults)
    }

    @Test func summariesThatNoLongerExistAreDropped() {
        let resolved = HomeShortcutItem.resolve([
            ["type": "summary", "key": "removed_summary"],
            ["type": "custom", "path": "/garden"],
        ])
        #expect(!resolved.contains(.summary(key: "removed_summary", isHidden: false)))
        #expect(resolved[0] == .custom(path: "/garden", label: nil, icon: nil, color: nil))
    }

    @Test func aCustomShortcutKeepsItsLabelIconAndColor() {
        let resolved = HomeShortcutItem.resolve([
            ["type": "custom", "path": "/garden", "label": "Garden", "icon": "mdi:flower", "color": "green"],
            // Without a path a shortcut leads nowhere and is dropped.
            ["type": "custom", "label": "Nowhere"],
        ])
        #expect(resolved.first == .custom(path: "/garden", label: "Garden", icon: "mdi:flower", color: "green"))
        #expect(resolved.count == 1 + defaults.count)
    }
}
