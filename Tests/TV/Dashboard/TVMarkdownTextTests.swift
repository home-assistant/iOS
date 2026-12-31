#if os(tvOS)
@testable import HADashboardTVKit
import Testing

@MainActor
struct TVMarkdownTextTests {
    private func plain(_ line: String) -> String {
        String(TVMarkdownText.line(line).text.characters)
    }

    @Test func aHeadingLosesItsMarks() {
        #expect(plain("## Kitchen") == "Kitchen")
        #expect(TVMarkdownText.line("## Kitchen").isHeading)
    }

    @Test func aListItemHasABullet() {
        #expect(plain("- One") == "• One")
        #expect(plain("* Two") == "• Two")
    }

    @Test func emphasisIsNotWritten() {
        #expect(plain("Some **bold** text") == "Some bold text")
        #expect(!TVMarkdownText.line("Some **bold** text").isHeading)
    }

    @Test func theFrontendsElementsAreTakenOut() {
        #expect(plain("<ha-alert alert-type=\"info\">Mind the step</ha-alert>") == "Mind the step")
    }
}
#endif
