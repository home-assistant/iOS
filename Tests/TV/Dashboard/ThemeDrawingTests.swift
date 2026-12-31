#if os(tvOS)
@testable import HADashboardTVKit
import SwiftUI
import Testing

@MainActor
struct ThemeDrawingTests {
    private let theme = ResolvedTheme(name: "test", isDark: true, rules: [
        "red-color": "#ff0000", "state-light-active-color": "#00ff00", "state-inactive-color": "#0000ff",
    ])
    private let red = Color(ThemeColor(red: 255, green: 0, blue: 0))
    private let green = Color(ThemeColor(red: 0, green: 255, blue: 0))
    private let blue = Color(ThemeColor(red: 0, green: 0, blue: 255))

    /// A variable the theme engine does not know would draw nothing at all.
    @Test(arguments: ThemeVariable.allCases)
    func everyVariableDrawnWithIsOneTheFrontendHas(variable: ThemeVariable) {
        #expect(ResolvedTheme.light.color(of: variable.rawValue) != nil)
        #expect(ResolvedTheme.dark.color(of: variable.rawValue) != nil)
    }

    @Test func aConfiguredColourShowsOnlyWhileActive() {
        let active = DashboardEntityColor(configuredName: "red", isActive: true, fallback: .inactive)
        let atRest = DashboardEntityColor(configuredName: "red", isActive: false, fallback: .inactive)
        #expect(theme.color(active) == red)
        #expect(theme.color(atRest) == blue)
    }

    @Test func aLightIsDrawnInTheColourItShinesIn() {
        let light = DashboardEntityColor(
            isActive: true,
            lightRGB: [255, 0, 0],
            themeVariables: ["--state-light-active-color"],
            fallback: .icon
        )
        #expect(theme.color(light) == red)
    }

    @Test func theFirstVariableTheThemeHasWins() {
        let entity = DashboardEntityColor(
            isActive: true,
            themeVariables: ["--no-such-color", "--state-light-active-color"],
            fallback: .icon
        )
        #expect(theme.color(entity) == green)
    }

    @Test(arguments: ["state", "none", "", "not-a-colour"])
    func aNameThatIsNoColourIsNone(name: String) {
        #expect(theme.color(named: name) == nil)
    }

    @Test func aHexColourIsRead() {
        #expect(theme.color(named: "#ff0000") == red)
    }

    @Test func theFrontendsLightPageIsDarkerOnATelevision() {
        let page = Color(ThemeColor(red: 242, green: 242, blue: 242))
        #expect(ResolvedTheme.light.onTelevision.color(.background) == page)
        let accent = ResolvedTheme(name: "test", isDark: false, rules: ["primary-color": "#ff0000"]).onTelevision
        #expect(accent.color(.background) == page)
        #expect(accent.color(.primary) == red)
    }

    @Test(arguments: [
        ResolvedTheme.dark,
        ResolvedTheme(name: "page", isDark: false, rules: ["primary-background-color": "#ff0000"]),
        ResolvedTheme(name: "cards", isDark: false, rules: ["card-background-color": "#ff0000"]),
    ])
    func aThemeWithColoursOfItsOwnKeepsThem(theme: ResolvedTheme) {
        #expect(theme.onTelevision == theme)
    }
}
#endif
