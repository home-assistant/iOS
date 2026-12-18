@testable import HADashboardRuntime
import Testing

/// The CSS colours a theme writes, read as the browser reads them.
struct ThemeColorTests {
    @Test(arguments: [
        ("#03a9f4", ThemeColor(red: 3, green: 169, blue: 244)),
        ("#FFF", ThemeColor(red: 255, green: 255, blue: 255)),
        ("  #000000  ", ThemeColor(red: 0, green: 0, blue: 0)),
        ("#ff000080", ThemeColor(red: 255, green: 0, blue: 0, alpha: 128.0 / 255)),
        ("#f008", ThemeColor(red: 255, green: 0, blue: 0, alpha: 136.0 / 255)),
        ("rgb(3, 169, 244)", ThemeColor(red: 3, green: 169, blue: 244)),
        ("rgba(3, 169, 244, 0.5)", ThemeColor(red: 3, green: 169, blue: 244, alpha: 0.5)),
        ("rgb(3 169 244 / 50%)", ThemeColor(red: 3, green: 169, blue: 244, alpha: 0.5)),
        ("rgb(300, -4, 12)", ThemeColor(red: 255, green: 0, blue: 12)),
        ("transparent", ThemeColor(red: 0, green: 0, blue: 0, alpha: 0)),
        ("Orange", ThemeColor(red: 255, green: 165, blue: 0)),
    ])
    func aColourIsRead(css: String, color: ThemeColor) {
        #expect(ThemeColor(css: css) == color)
    }

    @Test(arguments: ["", "#12", "#gggggg", "rgb(1, 2)", "rgb(a, b, c)", "hsl(0, 100%, 50%)", "var(--primary-color)"])
    func whatIsNotAColourIsNotRead(css: String) {
        #expect(ThemeColor(css: css) == nil)
    }

    @Test func aChannelCanBeAPercentage() {
        #expect(ThemeColor(css: "rgb(100%, 0%, 100%)")?.hex == "#ff00ff")
        // Half of 255 rounds up, as a browser rounds it: 50 × 2.55 lands just under 127.5.
        #expect(ThemeColor(css: "rgb(50%, 50%, 50%)")?.hex == "#808080")
        #expect(ThemeColor(css: "rgba(0%, 0%, 0%, 25%)")?.alpha == 0.25)
    }

    @Test func aColourIsWrittenAsHexAndAsARGBTriplet() {
        let color = ThemeColor(red: 3.4, green: 169.6, blue: 300)

        #expect(color.hex == "#03aaff")
        #expect(color.rgbTriplet == "3, 170, 300")
        #expect(ThemeColor(red: 0, green: 0, blue: 0, alpha: 0.5).hex == "#000000")
    }
}
