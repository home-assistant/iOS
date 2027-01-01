#if os(tvOS)
@testable import HADashboardTVKit
import SwiftUI
import Testing

struct FocusColorTests {
    private func contrast(_ first: Color, _ second: Color) -> CGFloat {
        func luminance(_ color: Color) -> CGFloat {
            var red: CGFloat = 0, green: CGFloat = 0, blue: CGFloat = 0, alpha: CGFloat = 0
            UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
            func linear(_ value: CGFloat) -> CGFloat {
                value <= 0.03928 ? value / 12.92 : pow((value + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        }
        let values = [luminance(first), luminance(second)].sorted()
        return (values[1] + 0.05) / (values[0] + 0.05)
    }

    @Test(arguments: [ResolvedTheme.dark, .light])
    func whatHasFocusCanBeRead(theme: ResolvedTheme) {
        #expect(contrast(theme.focusFill, theme.focusText) > 7)
    }

    /// The line of a graph is on a card, or on the page when the graph is open.
    @Test(arguments: [ResolvedTheme.dark, .light])
    func theMomentReadOfAGraphStandsOut(theme: ResolvedTheme) {
        #expect(contrast(theme.marker, theme.color(.card)) > 7)
        #expect(contrast(theme.marker, theme.color(.background)) > 7)
    }
}
#endif
