import HAIconic
import Testing

/// Finding an icon by the name the server sends, after the app has turned it into the font's
/// spelling: lower case words joined with underscores, without a prefix.
struct MaterialDesignIconsLookupTests {
    @Test(arguments: [
        ("lightbulb", MaterialDesignIcons.lightbulbIcon),
        ("thermometer", .thermometerIcon),
        ("home_assistant", .homeAssistantIcon),
        ("weather_partly_cloudy", .weatherPartlyCloudyIcon),
        ("ab_testing", .abTestingIcon),
        ("zodiac_virgo", .zodiacVirgoIcon),
    ])
    func anIconIsFoundByItsName(name: String, icon: MaterialDesignIcons) {
        let found = MaterialDesignIcons(named: name)
        #expect(found == icon)
        #expect(found.name == icon.name)
        #expect(found.unicode == icon.unicode)
    }

    @Test(arguments: ["LIGHTBULB", "Lightbulb", "lightBulb"])
    func theNameIsReadWithoutRegardToCase(name: String) {
        #expect(MaterialDesignIcons(named: name) == .lightbulbIcon)
    }

    @Test(arguments: ["", "not_an_icon", "lightbulb ", " lightbulb"])
    func anUnknownNameFallsBackToTheFirstIcon(name: String) throws {
        let first = try #require(MaterialDesignIcons.allCases.first)
        #expect(MaterialDesignIcons(named: name) == first)
        #expect(first == .abTestingIcon)
    }

    @Test func anUnknownNameFallsBackToTheFallbackGiven() {
        #expect(MaterialDesignIcons(named: "not_an_icon", fallback: .alertCircleIcon) == .alertCircleIcon)
        #expect(MaterialDesignIcons(named: "lightbulb", fallback: .alertCircleIcon) == .lightbulbIcon)
    }

    /// The prefixes (`mdi:`, `hass:`) and the frontend's hyphens are taken off by the app before it
    /// asks (`String.normalizingIconString` in Shared); the package only knows the font's own names.
    @Test(arguments: ["mdi:lightbulb", "hass:lightbulb", "mdi:weather-partly-cloudy", "weather-partly-cloudy"])
    func aNameAsTheServerWritesItIsNotRecognised(name: String) {
        #expect(MaterialDesignIcons(named: name, fallback: .alertCircleIcon) == .alertCircleIcon)
    }

    @Test func everyIconIsListedOnceUnderItsOwnName() {
        let icons = MaterialDesignIcons.allCases
        #expect(icons.count == MaterialDesignIcons.count)
        #expect(Set(icons.map(\.name)).count == icons.count)
        #expect(Set(icons.map(\.unicode)).count == icons.count)
        for icon in icons {
            #expect(MaterialDesignIcons(named: icon.name) == icon, "\(icon.name)")
        }
    }

    @Test func everyNameIsLowerCaseWordsJoinedWithUnderscores() {
        let allowed = Set("abcdefghijklmnopqrstuvwxyz0123456789_")
        let misspelled = MaterialDesignIcons.allCases.map(\.name).filter { !$0.allSatisfy(allowed.contains) }
        #expect(misspelled.isEmpty)
    }

    /// Material Design Icons puts its glyphs in the Supplementary Private Use Area-A, one code point each.
    @Test func everyGlyphIsOnePrivateUseCharacter() {
        let outside = MaterialDesignIcons.allCases.filter { icon in
            let scalars = icon.unicode.unicodeScalars
            guard scalars.count == 1, let scalar = scalars.first else { return true }
            return !(0xF0000 ... 0xFFFFD).contains(scalar.value)
        }
        #expect(outside.map(\.name).isEmpty)
    }

    @Test func twoIconsAreEqualWhenTheyDrawTheSameGlyph() {
        let found = MaterialDesignIcons(named: "lightbulb")
        #expect(found == MaterialDesignIcons.lightbulbIcon)
        #expect(found.hashValue == MaterialDesignIcons.lightbulbIcon.hashValue)
        #expect(found != MaterialDesignIcons.lightbulbOnIcon)
        #expect(Set([found, .lightbulbIcon, .lightbulbOnIcon]).count == 2)
    }

    @Test func anIconDescribesItselfByName() {
        #expect(MaterialDesignIcons.lightbulbIcon.description == "<MaterialDesignIcons: lightbulb>")
    }

    @Test func theFontIsNamedForTheIcons() {
        #expect(MaterialDesignIcons.familyName == "MaterialDesignIcons")
    }
}
