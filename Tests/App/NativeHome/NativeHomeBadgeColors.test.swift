@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// The notifications' count is in the accent colour the user picked, wherever the bell is.
///
/// `.serialized`, `.sharedState`: the theme is one for the whole app.
@Suite(.serialized, .sharedState)
@MainActor
struct NativeHomeBadgeColorsTests {
    private let picked = HAThemePalette(
        id: "picked",
        light: [
            "accent-color": HAThemeRGBA(red: 0, green: 128, blue: 0),
            "text-accent-color": HAThemeRGBA(red: 255, green: 255, blue: 0),
        ],
        dark: ["accent-color": HAThemeRGBA(red: 0, green: 0, blue: 255)]
    )

    private func parts(_ color: Color, _ style: UIUserInterfaceStyle = .light) -> [Int] {
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0
        UIColor(color).resolvedColor(with: UITraitCollection(userInterfaceStyle: style))
            .getRed(&red, green: &green, blue: &blue, alpha: nil)
        return [red, green, blue].map { Int(($0 * 255).rounded()) }
    }

    private func withTheme(_ palette: HAThemePalette?, _ body: () throws -> Void) rethrows {
        let previous = HAThemeStore.current
        HAThemeStore.current = palette
        defer { HAThemeStore.current = previous }
        try body()
    }

    @Test func theCountIsInTheAccentColourOfTheTheme() {
        withTheme(picked) {
            #expect(parts(NativeHomeBadgeColors.background) == [0, 128, 0])
            #expect(parts(NativeHomeBadgeColors.text) == [255, 255, 0])
            #expect(parts(NativeHomeBadgeColors.background, .dark) == [0, 0, 255])
        }
    }

    @Test func withoutAThemeItIsInTheFrontendsOwn() {
        withTheme(nil) {
            #expect(parts(NativeHomeBadgeColors.background) == [255, 152, 0])
            #expect(parts(NativeHomeBadgeColors.text) == [255, 255, 255])
        }
    }

    /// The bell of the More tab has the same colours as a page's. With the web frontend, it has what
    /// that said last.
    @Test(arguments: [true, false])
    func theTabBarsBellFollowsWhatDrawsThePages(isNativeHome: Bool) {
        let viewModel = NativeTabBarViewModel.preview(
            nativeHomeState: NativeHomeState(isEnabled: isNativeHome),
            suiteName: "NativeHomeBadgeColorsTests.bell"
        )
        defer { viewModel.nativeHome.stop() }
        withTheme(picked) {
            #expect(viewModel.isNativeHome == isNativeHome)
            #expect(parts(viewModel.pageBadgeColor) == (isNativeHome ? [0, 128, 0] : parts(viewModel.badgeColor)))
            #expect(
                parts(viewModel.pageBadgeTextColor)
                    == (isNativeHome ? [255, 255, 0] : parts(viewModel.badgeTextColor))
            )
        }
    }
}
