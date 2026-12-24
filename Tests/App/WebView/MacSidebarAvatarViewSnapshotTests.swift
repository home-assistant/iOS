@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing

@MainActor
struct MacSidebarAvatarViewSnapshotTests {
    @Test func avatarRendersWithTheAppsDefaultAccentColorWhenNoneIsGiven() {
        assertLightDarkSnapshots(
            of: MacSidebarAvatarView(server: ServerFixture.standard, title: "Bruno", user: nil, size: 20),
            layout: .fixed(width: 40, height: 40)
        )
    }

    @Test func thePictureHasTheAppsAccentColorBehindItWhenNoneIsGiven() {
        // The colour is a dynamic one, made anew each time: only what it resolves to can be compared.
        let accentColor = UIColor(MacSidebarAvatarContent(picture: nil, title: "Bruno", size: 20).accentColor)
        for style in [UIUserInterfaceStyle.light, .dark] {
            let traits = UITraitCollection(userInterfaceStyle: style)
            #expect(accentColor.resolvedColor(with: traits) == UIColor(Color.haPrimary).resolvedColor(with: traits))
        }
    }
}
