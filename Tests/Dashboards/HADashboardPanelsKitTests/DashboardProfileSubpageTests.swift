@testable import HADashboardPanelsKit
import Testing

/// Which of the profile's pages an address opens.
struct DashboardProfileSubpageTests {
    @Test func anAddressOpensItsPageAboveTheFirst() {
        #expect(DashboardProfileSubpage(address: "/profile/preferences") == .appearance)
        #expect(DashboardProfileSubpage(address: "/profile/localization") == .localization)
        #expect(DashboardProfileSubpage(address: "/profile/security?edit=1") == .security)
    }

    @Test func otherAddressesStayOnTheFirstPage() {
        for address in ["/profile", "/profile/general", "/profile/dashboard", "/profile/browser", "/profile/x", "/x"] {
            #expect(DashboardProfileSubpage(address: address) == nil, "\(address)")
        }
        #expect(DashboardProfileSubpage(address: nil) == nil)
    }
}
