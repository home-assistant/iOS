import Testing
@testable import TVApp

struct TVAppearanceTests {
    @Test(arguments: [true, false])
    func autoIsAsTheAppleTVIs(isSystemDark: Bool) {
        #expect(TVAppearance.auto.isDark(isSystemDark: isSystemDark) == isSystemDark)
    }

    @Test(arguments: [true, false])
    func aChoiceComesBeforeTheAppleTV(isSystemDark: Bool) {
        #expect(TVAppearance.dark.isDark(isSystemDark: isSystemDark))
        #expect(!TVAppearance.light.isDark(isSystemDark: isSystemDark))
    }

    @Test func selectingItGoesThroughAllOfThem() {
        #expect(TVAppearance.auto.next == .light)
        #expect(TVAppearance.light.next == .dark)
        #expect(TVAppearance.dark.next == .auto)
    }

    /// The name is what is kept, and has to be read again by a later version.
    @Test func isKeptByName() {
        #expect(TVAppearance.allCases.map(\.rawValue) == ["auto", "light", "dark"])
    }
}
