import Foundation

extension HAThemeMetrics {
    /// What a resolved theme sets that is not a colour: every variable of its rules that comes to
    /// a single length or number, every `…shadow` variable that comes to a `box-shadow` and every
    /// `…backdrop-filter` that comes to one (many variables say `none`, and only for a shadow does
    /// that mean "no shadow"), and the families and weights of its `…font-family` and
    /// `…font-weight` variables. A `…margin` of several lengths comes as one length for each side,
    /// `…margin-top` and on.
    ///
    /// Only the theme's rules are read, not the frontend's light defaults under them: the design
    /// system already draws those, and a default must not pass for a theme's choice.
    init(_ theme: ResolvedTheme) {
        var lengths: [String: Double] = [:]
        var shadows: [String: [HAThemeShadow]] = [:]
        var filters: [String: HABackdropFilter] = [:]
        var numbers: [String: Double] = [:]
        var fontFamilies: [String: [String]] = [:]
        for name in theme.rules.keys {
            guard let value = theme.value(of: name) else {
                continue
            }
            if name.contains("font-family") {
                fontFamilies[name] = ThemeFont.families(css: value)
            } else if name.contains("font-weight") {
                numbers[name] = ThemeFont.weight(css: value)
            } else if let length = ThemeLength.points(css: value) {
                lengths[name] = length
            } else if name.hasSuffix("margin"), let sides = ThemeLength.sides(css: value) {
                lengths["\(name)-top"] = sides.top
                lengths["\(name)-right"] = sides.right
                lengths["\(name)-bottom"] = sides.bottom
                lengths["\(name)-left"] = sides.left
            } else if name.contains("shadow"), let list = ThemeShadow.list(css: value) {
                shadows[name] = list.map(HAThemeShadow.init)
            } else if name.hasSuffix("backdrop-filter"), let filter = ThemeBackdropFilter(css: value) {
                filters[name] = HABackdropFilter(filter)
            } else if let number = ThemeLength.unitless(css: value) {
                numbers[name] = number
            }
        }
        self.init(lengths: lengths, shadows: shadows, filters: filters, numbers: numbers, fontFamilies: fontFamilies)
    }
}
