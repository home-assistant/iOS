import Foundation
@testable import HAEntityDisplay
import Testing

/// The JavaScript conversions the frontend's logic leans on, each checked against what a browser
/// answers.
struct JavaScriptSemanticsTests {
    // MARK: - Number(string)

    @Test(arguments: [
        ("42", 42.0),
        ("42.0", 42),
        ("-3.5", -3.5),
        ("+7", 7),
        (".5", 0.5),
        ("5.", 5),
        ("1e3", 1000),
        ("1E-2", 0.01),
        ("  12  ", 12),
        ("\n12\t", 12),
        ("", 0),
        ("   ", 0),
        ("0x1f", 31),
        ("0b101", 5),
        ("0o17", 15),
        ("Infinity", .infinity),
        ("-Infinity", -.infinity),
    ])
    func numberFromString(string: String, expected: Double) {
        #expect(JSNumber.number(from: string) == expected)
    }

    @Test(arguments: [
        "abc", "12abc", "1,234", "1_000", "nan", "NaN", "inf", "infinity", "0x", "0xg", "-0x1f", "1e", "e5", ".", "--1",
        "1.2.3", "on", "unavailable", "0x1p3",
    ])
    func numberFromStringThatIsNotANumber(string: String) {
        #expect(JSNumber.number(from: string).isNaN)
    }

    @Test(arguments: [
        ("12.5", 12.5),
        ("12.5abc", 12.5),
        ("  7 days", 7),
        ("-0.25", -0.25),
        ("1e3x", 1000),
        ("1e", 1),
        (".5", 0.5),
        ("Infinityx", .infinity),
    ])
    func parseFloat(string: String, expected: Double) {
        #expect(JSNumber.parseFloat(string) == expected)
    }

    @Test func parseFloatOfSomethingThatDoesNotStartWithANumber() {
        #expect(JSNumber.parseFloat("abc").isNaN)
        #expect(JSNumber.parseFloat("").isNaN)
        #expect(JSNumber.parseFloat("-").isNaN)
    }

    // MARK: - String(number)

    @Test(arguments: [
        (42.0, "42"),
        (0, "0"),
        (-0.0, "0"),
        (0.5, "0.5"),
        (-12.25, "-12.25"),
        (71, "71"),
        (1e21, "1e+21"),
        (123_456_789_012_345_680_000, "123456789012345680000"),
        (1e-7, "1e-7"),
        (0.000001, "0.000001"),
        (1.5e-10, "1.5e-10"),
        (0.1 + 0.2, "0.30000000000000004"),
        (1_234_567.891, "1234567.891"),
        (.infinity, "Infinity"),
        (-.infinity, "-Infinity"),
    ])
    func stringFromNumber(number: Double, expected: String) {
        #expect(JSNumber.string(from: number) == expected)
    }

    @Test func stringFromNotANumber() {
        #expect(JSNumber.string(from: .nan) == "NaN")
    }

    @Test(arguments: [(2.5, 3.0), (-2.5, -2), (2.4, 2), (-2.6, -3), (0.5, 1), (-0.5, 0)])
    func mathRound(value: Double, expected: Double) {
        #expect(JSNumber.round(value) == expected)
    }

    @Test func numberRounding() {
        #expect(NumberRounding.round(95.756) == 95.76)
        #expect(NumberRounding.round(95.75, precision: 0) == 96)
        #expect(NumberRounding.round(95.75, precision: 1) == 95.8)
        #expect(NumberRounding.round(-1.005, precision: 2) == -1)
    }

    // MARK: - Values

    @Test func valuesFromJSONKeepTheirJavaScriptType() throws {
        let json = #"{"t": true, "f": false, "one": 1, "zero": 0, "s": "x", "n": null, "a": [1], "o": {"k": 1}}"#
        let object = try #require(JSONSerialization.jsonObject(with: Data(json.utf8)) as? [String: Any])
        guard case .bool(true) = JSValue(object["t"]) else { Issue.record("true is not a boolean"); return }
        guard case .bool(false) = JSValue(object["f"]) else { Issue.record("false is not a boolean"); return }
        guard case .number(1) = JSValue(object["one"]) else { Issue.record("1 is not a number"); return }
        guard case .number(0) = JSValue(object["zero"]) else { Issue.record("0 is not a number"); return }
        guard case .string("x") = JSValue(object["s"]) else { Issue.record("x is not a string"); return }
        guard case .null = JSValue(object["n"]) else { Issue.record("null is not null"); return }
        guard case .array = JSValue(object["a"]) else { Issue.record("[1] is not an array"); return }
        guard case .object = JSValue(object["o"]) else { Issue.record("{} is not an object"); return }
        guard case .undefined = JSValue(object["missing"]) else { Issue.record("a missing key is defined"); return }
    }

    @Test func swiftValuesKeepTheirJavaScriptType() {
        guard case .bool(true) = JSValue(true) else { Issue.record("true is not a boolean"); return }
        guard case .number(1) = JSValue(1) else { Issue.record("1 is not a number"); return }
        guard case .number(0.5) = JSValue(0.5) else { Issue.record("0.5 is not a number"); return }
        guard case .string("on") = JSValue("on") else { Issue.record("on is not a string"); return }
    }

    /// `String([1, null, "a", [2, 3]])`: the elements joined with commas, null and undefined as
    /// nothing, and nested arrays flattened the same way.
    @Test func stringOfAnArray() {
        #expect(JSValue([1, NSNull(), "a", [2, 3]] as [Any]).string == "1,,a,2,3")
        #expect(JSValue([Any]()).string == "")
        #expect(JSValue([true, 1.5] as [Any]).string == "true,1.5")
        #expect(JSValue(["a": 1]).string == "[object Object]")
    }

    @Test func truthiness() {
        #expect(!JSValue(nil).isTruthy)
        #expect(!JSValue(NSNull()).isTruthy)
        #expect(!JSValue("").isTruthy)
        #expect(!JSValue(0).isTruthy)
        #expect(!JSValue(false).isTruthy)
        #expect(!JSValue(Double.nan).isTruthy)
        #expect(JSValue("0").isTruthy)
        #expect(JSValue(1).isTruthy)
        #expect(JSValue([Any]()).isTruthy)
        #expect(JSValue([String: Any]()).isTruthy)
    }

    @Test func numberOfAValue() {
        #expect(JSValue(nil).number.isNaN)
        #expect(JSValue(NSNull()).number == 0)
        #expect(JSValue(true).number == 1)
        #expect(JSValue("1.5").number == 1.5)
        #expect(JSValue([Any]()).number == 0)
        #expect(JSValue(["5"]).number == 5)
        #expect(JSValue([1, 2]).number.isNaN)
        #expect(JSValue(["a": 1]).number.isNaN)
    }

    @Test func jsonStringify() {
        #expect(JSValue(["key": "value"]).json == #"{"key":"value"}"#)
        #expect(JSValue([1, "a", true, NSNull(), 1.5] as [Any]).json == #"[1,"a",true,null,1.5]"#)
        #expect(JSValue(["b": [1, 2], "a": ["c": false]] as [String: Any]).json == #"{"a":{"c":false},"b":[1,2]}"#)
        #expect(JSValue("say \"hi\"\n/path\\").json == #""say \"hi\"\n/path\\""#)
        #expect(JSValue("\u{01}é").json == "\"\\u0001é\"")
    }

    // MARK: - new Date(string)

    private let utc = TimeZone.gmt
    private let amsterdam = TimeZone(identifier: "Europe/Amsterdam") ?? .gmt

    @Test(arguments: [
        ("2020-01-01T12:00:00+00:00", "2020-01-01T12:00:00Z"),
        ("2020-01-01T12:00:00Z", "2020-01-01T12:00:00Z"),
        ("2020-01-01T13:00:00+01:00", "2020-01-01T12:00:00Z"),
        ("2020-01-01T07:00:00-0500", "2020-01-01T12:00:00Z"),
        ("2020-01-01T07:00-05", "2020-01-01T12:00:00Z"),
        // A date alone is midnight UTC.
        ("2020-01-01", "2020-01-01T00:00:00Z"),
        ("2020-01", "2020-01-01T00:00:00Z"),
        ("2020", "2020-01-01T00:00:00Z"),
        // A date and a time without an offset are in the device's time zone.
        ("2020-01-01T12:00:00", "2020-01-01T11:00:00Z"),
        ("2020-07-01 12:00:00", "2020-07-01T10:00:00Z"),
        ("2020-01-01T00:00", "2019-12-31T23:00:00Z"),
        ("2020-01-01T24:00:00Z", "2020-01-02T00:00:00Z"),
    ])
    func dateFromString(string: String, expected: String) {
        #expect(JSDate.parse(string, localTimeZone: amsterdam) == TestFixtures.date(iso: expected))
    }

    @Test func dateFromStringKeepsMilliseconds() {
        let date = JSDate.parse("2020-01-01T12:00:00.4+00:00", localTimeZone: utc)
        #expect(date == TestFixtures.date(iso: "2020-01-01T12:00:00Z").addingTimeInterval(0.4))
        // Python writes microseconds, of which a JavaScript date keeps the first three digits.
        let microseconds = JSDate.parse("2020-01-01T12:00:00.123999+00:00", localTimeZone: utc)
        #expect(microseconds == TestFixtures.date(iso: "2020-01-01T12:00:00Z").addingTimeInterval(0.123))
    }

    @Test(arguments: [
        "", "soon", "12:00:00", "2020-13-01", "2020-02-30", "2020-01-01T25:00:00", "2020-01-01T12:60:00",
        "2020-01-01T12:00:00+", "2020-01-01T12", "2020-01-01X12:00", "20-01-01", "2020-1-1", "January 1, 2020",
        "2020-01-01T12:00:00 UTC",
    ])
    func dateFromStringThatIsNotADate(string: String) {
        #expect(JSDate.parse(string, localTimeZone: utc) == nil)
    }
}
