@testable import Shared
import Testing

struct FrontendPluralCategoryTests {
    /// The forms of 0, 1, 2, 3, 5, 6, 11, 12, 21, 22, 101 and 102.
    @Test(arguments: [
        ("en", "other one other other other other other other other other other other"),
        ("ja", "other other other other other other other other other other other other"),
        ("zh-Hans", "other other other other other other other other other other other other"),
        ("pt-BR", "one one other other other other other other other other other other"),
        ("pl-PL", "many one few few many many many many many few many few"),
        ("ru", "many one few few many many many many one few one few"),
        ("cs", "other one few few other other other other other other other other"),
        ("sl", "other one two few other other other other other other one two"),
        ("he", "other one two other other other other other other other other other"),
        ("cy_GB", "zero one two few other many other other other other other other"),
    ])
    func theFormOfACountFollowsTheLanguage(language: String, expected: String) {
        let forms = [0, 1, 2, 3, 5, 6, 11, 12, 21, 22, 101, 102].map {
            FrontendPluralCategory(count: $0, language: language).rawValue
        }
        #expect(forms.joined(separator: " ") == expected)
    }

    @Test func aNegativeCountHasTheFormOfThePositiveOne() {
        #expect(FrontendPluralCategory(count: -1, language: "en") == .one)
    }
}
