import Foundation

extension HAThemeShadow {
    /// A shadow the theme engine read, as the design system draws it.
    init(_ shadow: ThemeShadow) {
        self.init(
            x: shadow.x,
            y: shadow.y,
            blur: shadow.blur,
            spread: shadow.spread,
            color: HAThemeRGBA(shadow.color),
            isInset: shadow.isInset
        )
    }
}
