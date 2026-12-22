import Foundation
@testable import Shared
import Testing

struct CSSColorTests {
    @Test(arguments: [
        ("rebeccapurple", "#663399"),
        ("  RebeccaPurple ", "#663399"),
        ("#0F0", "#00ff00"),
        ("#0f08", "#00ff00"),
        ("#AbCdEf", "#abcdef"),
        ("#abcdef80", "#abcdef"),
        ("rgb(102, 51, 153)", "#663399"),
        ("rgb(102 51 153 / 50%)", "#663399"),
        ("rgba(102,51,153,0.5)", "#663399"),
        ("rgb(100%, 0%, 50%)", "#ff0080"),
        ("rgb(300, -5, 12.6)", "#ff000d"),
        ("hsl(270, 50%, 40%)", "#663399"),
        ("hsla(270deg 50% 40% / 1)", "#663399"),
        ("hsl(-90, 50%, 40%)", "#663399"),
        ("hsl(120, 100%, 25%)", "#008000"),
    ])
    func convertsColorsTheFrontendAccepts(value: String, hex: String) {
        #expect(CSSColor.hex(value) == hex)
    }

    @Test(arguments: [
        "transparent",
        "#12345",
        "#ggg",
        "rgb(1, 2)",
        "rgb(1, 2, 3",
        "rgb(a, b, c)",
        "rgb(1%, b, 3)",
        "hsl(x, 1%, 2%)",
        "hsl(1, 2%, y)",
        "foo(1, 2, 3)",
        "",
    ])
    func rejectsAnythingElse(value: String) {
        #expect(CSSColor.hex(value) == nil)
    }
}
