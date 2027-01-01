@testable import HADashboardPanelsKit
import HADashboardUIKit
import Testing

/// What a built-in panel is called where the dashboards and the sidebar are managed, by the title
/// the server gives it, which is not always the panel's address.
struct DashboardsPanelTitleTests {
    private let strings = DashboardsManagementStrings()

    @Test(arguments: [
        ("media_browser", "Media"), ("media-browser", "Media"), ("states", "Overview"), ("energy", "Energy"),
    ])
    func aBuiltInPanelTakesTheFrontendsWord(title: String, expected: String) {
        #expect(strings.panelTitle(title) == expected)
    }

    @Test func anyOtherTitleIsThePanelsOwn() {
        #expect(strings.panelTitle("Kitchen") == nil)
        #expect(strings.panelTitle(nil) == nil)
    }
}
