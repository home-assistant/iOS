@testable import HomeAssistant
@testable import Shared
import Testing

/// The built-in pages and the map strategy are named as the server names them.
struct NativeHomePanelTests {
    @Test func thePanelsAreNamedAsTheServerServesThem() {
        #expect(NativeHomePanel.allCases.map(\.rawValue) == [
            "energy", "map", "todo", "calendar", "media-browser", "profile",
        ])
        #expect(NativeHomePanel.profile.rawValue == ProfileSection.panel)
    }

    @Test(arguments: [
        (NativeHomePanel.energy, NativeDashboardLocation.energy),
        (.map, .map),
        (.todo, .todo),
        (.calendar, .calendar),
        (.mediaBrowser, .mediaBrowser),
        (.profile, .profile),
    ])
    func aPanelLeadsToItsPage(panel: NativeHomePanel, location: NativeDashboardLocation) {
        #expect(panel.location == location)
    }

    @Test func theMapIsRecognizedByItsStrategy() {
        #expect(NativeHomeDashboardStrategy.allCases.map(\.rawValue) == ["map", "unknown"])
        #expect(NativeHomeDashboardStrategy(configuration: ["strategy": ["type": "map"]]) == .map)
        #expect(NativeHomeDashboardStrategy(configuration: ["strategy": ["type": "areas"]]) == .unknown)
        #expect(NativeHomeDashboardStrategy(configuration: ["views": []]) == nil)
        #expect(NativeHomeDashboardStrategy(configuration: nil) == nil)
        #expect(NativeHomeViewModel.isMap(["strategy": ["type": "map"]]))
        #expect(!NativeHomeViewModel.isMap(["views": []]))
    }
}
