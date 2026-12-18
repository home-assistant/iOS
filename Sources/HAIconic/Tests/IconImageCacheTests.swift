@testable import HAIconic
import Testing
import UIKit

/// The bitmaps behind `IconDrawable.image(ofSize:color:)` are drawn once per glyph, size, colour and
/// insets. Every test asks for names of its own, because the cache is shared by the whole process.
struct IconImageCacheTests {
    init() {
        MaterialDesignIcons.register()
    }

    private final class RenderCounter {
        private(set) var count = 0

        func render() -> UIImage {
            count += 1
            return UIGraphicsImageRenderer(size: CGSize(width: 1, height: 1)).image { _ in }
        }
    }

    private static func image(
        _ name: String,
        familyName: String = MaterialDesignIcons.familyName,
        size: CGSize = CGSize(width: 24, height: 24),
        color: UIColor? = .black,
        edgeInsets: UIEdgeInsets = .zero,
        counter: RenderCounter
    ) -> UIImage {
        IconImageCache.shared.image(
            familyName: familyName,
            name: name,
            size: size,
            color: color,
            edgeInsets: edgeInsets,
            render: counter.render
        )
    }

    @Test func theSameKeyIsDrawnOnce() {
        let counter = RenderCounter()
        let first = Self.image("cache-same-key", counter: counter)
        let second = Self.image("cache-same-key", counter: counter)
        #expect(counter.count == 1)
        #expect(first === second)
    }

    @Test func anotherSizeIsDrawnAgain() {
        let counter = RenderCounter()
        let small = Self.image("cache-size", size: CGSize(width: 24, height: 24), counter: counter)
        let large = Self.image("cache-size", size: CGSize(width: 48, height: 48), counter: counter)
        let wide = Self.image("cache-size", size: CGSize(width: 48, height: 24), counter: counter)
        #expect(counter.count == 3)
        #expect(small !== large && large !== wide)
    }

    @Test func anotherColourIsDrawnAgain() {
        let counter = RenderCounter()
        let red = Self.image("cache-colour", color: .red, counter: counter)
        let blue = Self.image("cache-colour", color: .blue, counter: counter)
        let none = Self.image("cache-colour", color: nil, counter: counter)
        #expect(counter.count == 3)
        #expect(red !== blue && blue !== none)
        _ = Self.image("cache-colour", color: UIColor(red: 1, green: 0, blue: 0, alpha: 1), counter: counter)
        #expect(counter.count == 3, "the same colour made another way is the same key")
    }

    @Test func otherInsetsAreDrawnAgain() {
        let counter = RenderCounter()
        _ = Self.image("cache-insets", counter: counter)
        _ = Self.image("cache-insets", edgeInsets: UIEdgeInsets(top: 1, left: 0, bottom: 0, right: 0), counter: counter)
        _ = Self.image("cache-insets", edgeInsets: UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 1), counter: counter)
        #expect(counter.count == 3)
    }

    @Test func anotherGlyphIsDrawnAgain() {
        let counter = RenderCounter()
        _ = Self.image("cache-glyph-a", counter: counter)
        _ = Self.image("cache-glyph-b", counter: counter)
        #expect(counter.count == 2)
    }

    /// A grey made with `white:` has no red, green and blue to read, only white and alpha.
    @Test func aGreyIsKeyedByItsWhite() {
        let counter = RenderCounter()
        _ = Self.image("cache-grey", color: UIColor(white: 0.5, alpha: 1), counter: counter)
        _ = Self.image("cache-grey", color: UIColor(white: 0.5, alpha: 1), counter: counter)
        _ = Self.image("cache-grey", color: UIColor(white: 0.25, alpha: 1), counter: counter)
        #expect(counter.count == 2)
    }

    /// A dynamic colour is keyed by what it resolves to, so a light-mode bitmap is not handed back
    /// in dark mode.
    @Test func aDynamicColourIsKeyedByWhatItResolvesTo() {
        let counter = RenderCounter()
        let dynamic = UIColor { $0.userInterfaceStyle == .dark ? .white : .black }
        UITraitCollection(userInterfaceStyle: .light).performAsCurrent {
            _ = Self.image("cache-dynamic", color: dynamic, counter: counter)
            _ = Self.image("cache-dynamic", color: dynamic, counter: counter)
        }
        #expect(counter.count == 1)
        UITraitCollection(userInterfaceStyle: .dark).performAsCurrent {
            _ = Self.image("cache-dynamic", color: dynamic, counter: counter)
        }
        #expect(counter.count == 2)
    }

    /// A pattern colour has no components to key on, so it is drawn every time.
    @Test func aPatternColourIsNotCached() {
        let counter = RenderCounter()
        let tile = UIGraphicsImageRenderer(size: CGSize(width: 2, height: 2)).image { _ in }
        let pattern = UIColor(patternImage: tile)
        _ = Self.image("cache-pattern", color: pattern, counter: counter)
        _ = Self.image("cache-pattern", color: pattern, counter: counter)
        #expect(counter.count == 2)
    }

    /// Until its font is registered every glyph draws as the same missing-character box, which must
    /// not outlive the registration.
    @Test func nothingIsCachedForAFontThatIsNotRegistered() {
        let counter = RenderCounter()
        _ = Self.image("cache-no-font", familyName: "NotARegisteredIconFont", counter: counter)
        _ = Self.image("cache-no-font", familyName: "NotARegisteredIconFont", counter: counter)
        #expect(counter.count == 2)
    }

    @Test func anIconHandsBackTheImageItDrewBefore() {
        let size = CGSize(width: 31, height: 31)
        let first = MaterialDesignIcons.weatherSunnyIcon.image(ofSize: size, color: .orange)
        let second = MaterialDesignIcons(named: "weather_sunny").image(ofSize: size, color: .orange)
        let other = MaterialDesignIcons.weatherSunnyIcon.image(ofSize: size, color: .purple)
        #expect(first === second)
        #expect(first !== other)
    }
}
