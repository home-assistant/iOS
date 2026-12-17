import Foundation

/// One colour of a picture and how much of the picture it is: `@vibrant/color`'s `Swatch`.
struct ArtworkSwatch: Equatable {
    let red: Int
    let green: Int
    let blue: Int
    /// How many of the picture's pixels fell in this colour.
    let population: Int

    /// How bright the colour reads, from 0 to 255: `getYiq`.
    var yiq: Double {
        Double(red * 299 + green * 587 + blue * 114) / 1000
    }

    /// The contrast between two colours as WCAG measures it, rounded to two decimals as the
    /// frontend's `getRGBContrastRatio` does.
    func contrastRatio(with other: ArtworkSwatch) -> Double {
        let lighter = max(luminance, other.luminance)
        let darker = min(luminance, other.luminance)
        return ((lighter + 0.05) / (darker + 0.05) * 100).rounded() / 100
    }

    /// The colour's relative luminance, from 0 to 1.
    private var luminance: Double {
        let channels = [red, green, blue].map { channel -> Double in
            let value = Double(channel) / 255
            return value <= 0.04045 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
        }
        return 0.2126 * channels[0] + 0.7152 * channels[1] + 0.0722 * channels[2]
    }
}
