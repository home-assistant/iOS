#if os(iOS)
@testable import HADesignSystem
import SwiftUI
import Testing
import UIKit

/// How a themed colour resolves: through the palette of where it is drawn, and to the frontend's
/// default for its variable when there is no palette or the palette does not set it.
///
/// Only the trait is set here, never `HAThemeStore.current`: that is process-wide, and the gallery
/// snapshots running alongside these depend on it being `nil`.
struct HAThemedColorTests {
    private static let palette = HAThemePalette(
        id: "test",
        light: [
            "primary-color": HAThemeRGBA(red: 255, green: 0, blue: 0),
            "red-color": HAThemeRGBA(red: 10, green: 20, blue: 30, alpha: 0.5),
        ],
        dark: ["primary-color": HAThemeRGBA(red: 0, green: 255, blue: 0)]
    )

    @available(iOS 17.0, *)
    private static func traits(dark: Bool, palette: HAThemePalette?) -> UITraitCollection {
        UITraitCollection { traits in
            traits.userInterfaceStyle = dark ? .dark : .light
            traits[HAThemePaletteTrait.self] = palette
        }
    }

    /// The colour's channels in 0–255 and its opacity, rounded so the comparison is exact.
    @available(iOS 17.0, *)
    private static func components(
        _ color: Color,
        dark: Bool,
        palette: HAThemePalette?
    ) throws -> [Double] {
        let resolved = UIColor(color).resolvedColor(with: traits(dark: dark, palette: palette))
        var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
        try #require(resolved.getRed(&red, green: &green, blue: &blue, alpha: &alpha))
        return [red * 255, green * 255, blue * 255, alpha * 100].map { Double($0).rounded() }
    }

    @available(iOS 17.0, *)
    @Test func withoutAPaletteTheFrontendDefaultIsDrawn() throws {
        // `--primary-color` is #009AC7 in both modes.
        #expect(try Self.components(.haPrimary, dark: false, palette: nil) == [0, 154, 199, 100])
        #expect(try Self.components(.haPrimary, dark: true, palette: nil) == [0, 154, 199, 100])
    }

    @available(iOS 17.0, *)
    @Test func thePaletteOfWhereItIsDrawnWins() throws {
        #expect(try Self.components(.haPrimary, dark: false, palette: Self.palette) == [255, 0, 0, 100])
        #expect(try Self.components(.haPrimary, dark: true, palette: Self.palette) == [0, 255, 0, 100])
    }

    /// The palette has no warning fill, so the frontend's own is drawn, still adapting to the mode.
    @available(iOS 17.0, *)
    @Test func aVariableThePaletteLeavesOutKeepsItsDefault() throws {
        #expect(try Self.components(.haWarning, dark: false, palette: Self.palette) == [255, 147, 66, 100])
        #expect(try Self.components(.haWarning, dark: true, palette: Self.palette) == [157, 56, 0, 100])
    }

    /// The generated `FrontendColors` resolve through the theme too, opacity included.
    @available(iOS 17.0, *)
    @Test func frontendVariablesAreThemedByTheirCSSName() throws {
        #expect(try Self.components(FrontendColors.redColor.color, dark: false, palette: Self.palette) == [
            10,
            20,
            30,
            50,
        ])
        // #f44336, the frontend's red, without the theme.
        #expect(try Self.components(FrontendColors.redColor.color, dark: false, palette: nil) == [244, 67, 54, 100])
    }
}
#endif
