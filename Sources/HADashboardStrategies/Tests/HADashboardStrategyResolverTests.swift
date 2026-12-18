import HADashboardKit
@testable import HADashboardStrategies
import Testing

/// Turning the `strategy:` entries of a dashboard into what they stand for.
struct HADashboardStrategyResolverTests {
    private let resolver = HADashboardStrategyResolver(hass: FixtureHome.snapshot)

    @Test func theResolverKnowsTheHomeAndWebpageDashboards() {
        #expect(HADashboardStrategyResolver.supportedDashboardStrategies == ["home", "iframe"])
        #expect(HADashboardStrategyResolver.summaryPanels == ["light", "climate", "security", "maintenance"])
    }

    @Test func aDashboardWithoutAStrategyIsReturnedAsItIs() throws {
        let dashboard = try HADashboardParser.dashboard(yaml: "views:\n  - title: Mine\n    cards: []\n")
        #expect(resolver.dashboard(dashboard) == dashboard)
        #expect(resolver.resolved(dashboard) == dashboard)
    }

    @Test func aStrategyTheResolverDoesNotKnowIsLeftAlone() throws {
        let dashboard = try HADashboardParser.dashboard(from: ["strategy": ["type": "custom:my-strategy"], "views": []])
        #expect(resolver.dashboard(dashboard) == dashboard)
        let view = HADashboardParser.view(from: ["strategy": ["type": "custom:my-view"], "title": "Mine"])
        #expect(resolver.view(view) == view)
    }

    @Test func aWebpageDashboardIsOneViewFramingThePage() throws {
        let dashboard = try HADashboardParser.dashboard(from: [
            "strategy": ["type": "iframe", "url": "https://example.com", "title": "Example"],
        ])
        let resolved = resolver.resolved(dashboard)
        let view = try #require(resolved.views.first)
        #expect(resolved.views.count == 1)
        #expect(view.type == .panel)
        #expect(view.title == "Example")
        #expect(view.cards.map(\.type) == ["iframe"])
        #expect(view.cards.first?.raw["url"]?.stringValue == "https://example.com")
    }

    @Test func aWebpageWithoutATitleHasNone() {
        #expect(IframeViewStrategy.generate(config: ["url": "https://example.com"]) == [
            "type": "panel",
            "cards": [["type": "iframe", "url": "https://example.com"]],
        ])
    }

    @Test func aGeneratedViewKeepsTheTitlePathAndIconItHad() throws {
        let area = try #require(resolver.homeDashboard().view(atPath: "areas-garage"))
        let view = resolver.view(area)
        #expect(view.title == "Garage")
        #expect(view.path == "areas-garage")
        #expect(view.isSubview)
        #expect(view.type == .sections)
        #expect(view.sections.count == 1)
    }

    @Test func anAreaThatIsGoneLeavesItsViewAsItWas() {
        let view = HADashboardParser.view(from: ["strategy": ["type": "home-area", "area": "cellar"], "path": "x"])
        #expect(resolver.view(view) == view)
    }

    @Test func resolvingADashboardGeneratesEveryView() {
        let resolved = resolver.resolved(resolver.homeDashboard())
        #expect(resolved.views.count == 8)
        #expect(resolved.views.allSatisfy { !$0.sections.isEmpty || !$0.cards.isEmpty })
    }

    @Test(arguments: ["light", "climate", "security", "maintenance"])
    func aSummaryPanelIsOneViewAtItsPath(panel: String) throws {
        let view = try #require(resolver.summaryView(panel: panel))
        #expect(view.path == panel)
        #expect(view.type == .sections)
        #expect(!view.sections.isEmpty)
    }

    @Test func aPanelThatIsNotASummaryHasNoView() {
        #expect(resolver.summaryView(panel: "energy") == nil)
    }

    @Test func theSummaryPanelsTakeTheUsersOptions() throws {
        let view = try #require(resolver.summaryView(panel: "light", options: ["hidden": ["light.porch"]]))
        let entities = view.sections.flatMap(\.cards).compactMap(\.entityId)
        #expect(!entities.contains("light.porch"))
        #expect(entities.contains("light.downstairs"))
    }

    @Test func theDefaultStringsAreTheFrontendsEnglish() {
        let strings = HomeDashboardStrings()
        #expect(HomeSummary.all.map(strings.label(for:)) == [
            "Alerts", "Lights", "Climate", "Security", "Media players", "Maintenance", "Today's energy", "Presence",
        ])
        #expect(strings.label(for: .unknown) == "")
    }

    @Test func everySummaryHasTheFrontendsIconAndColor() {
        #expect(HomeSummary.all.map(\.icon) == [
            "mdi:alarm-plus", "mdi:lamps", "mdi:home-thermometer", "mdi:security", "mdi:multimedia", "mdi:wrench",
            "mdi:lightning-bolt", "mdi:account-multiple",
        ])
        #expect(HomeSummary.all.map(\.color) == [
            "red", "amber", "deep-orange", "blue-grey", "blue", "grey", "amber", "green",
        ])
        #expect(HomeSummary.alerts.filters.isEmpty)
        #expect(HomeSummary.energy.filters.isEmpty)
    }
}
