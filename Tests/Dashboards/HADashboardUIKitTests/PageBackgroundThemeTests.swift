@testable import HADashboardUIKit
import SwiftUI
import Testing
import UIKit

/// What is drawn behind a page of what the theme asks for: with its picture, and without it.
@MainActor
struct PageBackgroundThemeTests {
    private static let page = page(background: "center / cover no-repeat url('/local/wall.jpg')")

    private static func page(background: String) -> ThemePage {
        ThemePage(theme: ThemeEngine.resolve(
            themes: DashboardThemes(themes: ["test": .init(variables: [
                "primary-background-color": "#f2f2f7",
                "ha-card-background": "rgba(255, 255, 255, 0.4)",
                "lovelace-background": background,
            ], light: [:])]),
            themeName: "test",
            isDark: false
        ))
    }

    private static func components(_ color: Color) -> Color.Resolved {
        color.resolve(in: EnvironmentValues())
    }

    @Test func aPictureThatWasFetchedIsDrawnOverThePagesColour() {
        let picture = DashboardPagePicture(image: UIImage(), size: CGSize(width: 40, height: 20))

        let background = HAPageBackground(Self.page) { $0 == "/local/wall.jpg" ? picture : nil }

        #expect(background.layers.count == 1)
        #expect(Self.components(background.color) == Self.components(Color(Self.page.color)))
    }

    @Test func itScrollsWithThePageUnlessItIsFixed() {
        let picture = DashboardPagePicture(image: UIImage(), size: CGSize(width: 40, height: 20))
        let fixed = Self.page(background: "fixed url('/local/wall.jpg')")

        #expect(!HAPageBackground(Self.page) { _ in picture }.isFixed)
        #expect(HAPageBackground(fixed) { _ in picture }.isFixed)
    }

    @Test func withoutItThePageIsTheColourSeeThroughCardsStandOutOn() {
        let background = HAPageBackground(Self.page) { _ in nil }

        #expect(background.layers.isEmpty)
        #expect(Self.page.fallbackColor != Self.page.color)
        #expect(Self.components(background.color) == Self.components(Color(Self.page.fallbackColor)))
    }
}
