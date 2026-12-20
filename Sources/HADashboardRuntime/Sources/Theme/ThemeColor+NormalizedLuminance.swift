import Foundation

public extension ThemeColor {
    /// The frontend's `normalizeLuminance` (`src/common/color/palette.ts`): the colour itself when
    /// its WCAG luminance is between 0.3 and 0.6, or else the colour of the same chroma and hue
    /// whose OKLCH lightness brings it to the nearer bound, so a primary colour the user picks stays
    /// readable on both themes.
    var normalizedLuminance: ThemeColor {
        let luminance = ThemeColorMath.luminance(self)
        guard luminance < Self.minimumLuminance || luminance > Self.maximumLuminance else {
            return self
        }
        let target = luminance < Self.minimumLuminance ? Self.minimumLuminance : Self.maximumLuminance
        var base = ThemeColorMath.oklch(self)
        // A binary search over the lightness, ten halvings deep, as the frontend's `findLightness`.
        var low = 0.0, high = 1.0
        var lightness = (low + high) / 2
        for iteration in 0 ... 10 {
            lightness = (low + high) / 2
            guard iteration < 10 else {
                break
            }
            let candidate: ThemeColorMath.Oklch = (lightness, base.c, base.h)
            let tested = ThemeColorMath.luminance(ThemeColorMath.color(candidate))
            if abs(tested - target) < 0.01 {
                break
            }
            if tested < target {
                low = lightness
            } else {
                high = lightness
            }
        }
        base.l = lightness
        return ThemeColorMath.color(base)
    }

    private static let minimumLuminance = 0.3
    private static let maximumLuminance = 0.6
}
