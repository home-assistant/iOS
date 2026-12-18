import Foundation

/// A theme as it applies to what is drawn: the variables it sets, over the frontend's defaults
/// for its mode, with every `var()` followed. The frontend's CSS custom properties once its
/// `applyThemesOnElement` has run.
public struct ResolvedTheme: Equatable, Hashable, Sendable {
    /// The theme's name, `nil` for no theme at all.
    public let name: String?
    public let isDark: Bool
    /// What the theme sets, by name without the leading `--`.
    public let rules: [String: String]

    public init(name: String?, isDark: Bool, rules: [String: String]) {
        self.name = name
        self.isDark = isDark
        self.rules = rules
    }

    /// The frontend's own theme, untouched.
    public static let light = ResolvedTheme(name: DashboardThemes.defaultName, isDark: false, rules: [:])
    public static let dark = ResolvedTheme(name: DashboardThemes.defaultName, isDark: true, rules: [:])

    /// A variable's declared value: the theme's, or the frontend's for the mode. Names are taken
    /// with or without their leading `--`.
    public func declaredValue(of variable: String) -> String? {
        let name = Self.name(of: variable)
        return rules[name] ?? (isDark ? FrontendThemeDefaults.dark[name] : nil) ?? FrontendThemeDefaults.light[name]
    }

    /// A variable's value with every `var()` in it replaced, as the browser computes it. `nil`
    /// when it is not declared or refers, without a fallback, to what is not.
    public func value(of variable: String) -> String? {
        value(of: Self.name(of: variable), visited: [])
    }

    /// The colour a variable resolves to. `nil` when it is not one.
    public func color(of variable: String) -> ThemeColor? {
        value(of: variable).flatMap(ThemeColor.init(css:))
    }

    /// The colour a CSS value resolves to, `var()`s and all: what a card's `color:` can say.
    public func color(css: String) -> ThemeColor? {
        substitute(css, visited: []).flatMap(ThemeColor.init(css:))
    }

    private func value(of name: String, visited: Set<String>) -> String? {
        guard !visited.contains(name), let declared = declaredValue(of: name) else {
            return nil
        }
        return substitute(declared, visited: visited.union([name]))
    }

    /// Replaces each `var(--name, fallback)` in a value with what it refers to, or its fallback.
    private func substitute(_ text: String, visited: Set<String>) -> String? {
        var result = ""
        var rest = Substring(text)
        while let start = rest.range(of: "var(") {
            result += rest[..<start.lowerBound]
            let afterOpen = start.upperBound
            guard let close = Self.matchingParenthesis(in: rest, from: afterOpen) else {
                return nil
            }
            let inner = rest[afterOpen ..< close]
            let (name, fallback) = Self.splitReference(inner)
            if let resolved = value(of: Self.name(of: name), visited: visited) {
                result += resolved
            } else if let fallback, let resolved = substitute(fallback, visited: visited) {
                result += resolved
            } else {
                return nil
            }
            rest = rest[rest.index(after: close)...]
        }
        result += rest
        return result.trimmingCharacters(in: .whitespaces)
    }

    private static func matchingParenthesis(in text: Substring, from start: Substring.Index) -> Substring.Index? {
        var depth = 1
        var index = start
        while index < text.endIndex {
            switch text[index] {
            case "(": depth += 1
            case ")":
                depth -= 1
                if depth == 0 {
                    return index
                }
            default: break
            }
            index = text.index(after: index)
        }
        return nil
    }

    /// `--name, fallback` → the name and the fallback, which may itself hold commas.
    private static func splitReference(_ inner: Substring) -> (String, String?) {
        var depth = 0
        for index in inner.indices {
            switch inner[index] {
            case "(": depth += 1
            case ")": depth -= 1
            case "," where depth == 0:
                let name = inner[..<index].trimmingCharacters(in: .whitespaces)
                let fallback = inner[inner.index(after: index)...].trimmingCharacters(in: .whitespaces)
                return (name, fallback)
            default: break
            }
        }
        return (inner.trimmingCharacters(in: .whitespaces), nil)
    }

    private static func name(of variable: String) -> String {
        variable.hasPrefix("--") ? String(variable.dropFirst(2)) : variable
    }
}
