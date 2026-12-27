@testable import Shared
import Testing

struct FrontendMessageFormatterTests {
    private static let polishDevices = """
    {count} {count, plural,
     one {urządzenie}
     few {urządzenia}
     many {urządzeń}
     other {urządzenia}
    }
    """

    private func format(
        _ message: String,
        _ values: [String: any CustomStringConvertible],
        language: String = "en"
    ) -> String {
        FrontendMessageFormatter(language: language).string(from: message, values: values)
    }

    @Test func textWithoutArgumentsStaysTheSame() {
        #expect(format("Channel #1", ["count": 2]) == "Channel #1")
    }

    @Test func argumentsAreFilledInByName() {
        #expect(format("{b} then { a }, {b}", ["a": "one", "b": 2]) == "2 then one, 2")
    }

    @Test func valuesAreNotReadAsMessages() {
        #expect(format("{name}", ["name": "{count} #"]) == "{count} #")
    }

    @Test func spacesAroundAGroupBecomeOne() {
        let message = "Stop {hasReason, select, true { because: {reason}} other {}}"
        #expect(format(message, ["hasReason": true, "reason": "Rain"]) == "Stop because: Rain")
    }

    @Test func anArgumentWithoutAValueStays() {
        #expect(format("Rebuild {device}", [:]) == "Rebuild {device}")
    }

    @Test(arguments: [(0, "0 devices"), (1, "1 device"), (7, "7 devices")])
    func pluralsFollowTheCount(count: Int, expected: String) {
        #expect(format("{n, plural, one {# device} other {# devices}}", ["n": count]) == expected)
    }

    @Test func anExactCountWinsOverItsCategory() {
        let message = "{n, plural, =0 {None} =1 {Only one} one {# device} other {# devices}}"
        #expect(format(message, ["n": 0]) == "None")
        #expect(format(message, ["n": 1]) == "Only one")
        #expect(format(message, ["n": 2]) == "2 devices")
    }

    @Test(arguments: [(1, "1 urządzenie"), (3, "3 urządzenia"), (5, "5 urządzeń"), (12, "12 urządzeń")])
    func pluralsUseTheFormsOfTheLanguage(count: Int, expected: String) {
        #expect(format(Self.polishDevices, ["count": count], language: "pl-PL") == expected)
    }

    @Test func aMissingPluralFormFallsBackToOther() {
        #expect(format("{n, plural, one {device} other {devices}}", ["n": 3], language: "pl") == "devices")
    }

    @Test func branchesCanHoldArgumentsAndOtherGroups() {
        let message = "{n, plural, one {{kind, select, light {# light in {area}} other {# entity}}} other {many}}"
        #expect(format(message, ["n": 1, "kind": "light", "area": "Kitchen"]) == "1 light in Kitchen")
        #expect(format(message, ["n": 1, "kind": "fan", "area": "Kitchen"]) == "1 entity")
    }

    @Test func theArgumentsOfAMessageIncludeThoseInItsBranches() {
        let message = "{ a } {n, plural, one {# in {area}} other {{kind, select, other {{b}}}}}"
        #expect(FrontendMessageFormatter.arguments(in: message) == ["a", "n", "area", "kind", "b"])
        #expect(FrontendMessageFormatter.arguments(in: "Plain").isEmpty)
    }

    @Test(arguments: ["Broken {name", "{n, plural, one {a}}", "{n, date, short}"])
    func whatCannotBeReadStaysAsWritten(message: String) {
        #expect(format(message, ["name": "x", "n": 2]) == message)
    }
}
