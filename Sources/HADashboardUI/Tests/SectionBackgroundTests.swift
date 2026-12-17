@testable import HADashboardUI
import Testing

/// A section's configured background, against the frontend's `section.ts` and
/// `sections-background-alignment.ts`.
struct SectionBackgroundTests {
    private func background(_ value: Any?) -> DashboardSectionBackground? {
        DashboardSectionBackground(value.map { HADashboardValue(any: $0) })
    }

    @Test func aSectionAsksForTheThemesBackgroundOrItsOwn() {
        #expect(background(nil) == nil)
        #expect(background(false) == nil)
        #expect(background("yes") == nil)

        let themed = background(true)
        #expect(themed?.color == nil)
        #expect(themed?.opacity == nil)

        let own = background(["color": "red", "opacity": 20] as [String: Any])
        #expect(own?.color == "red")
        #expect(own?.opacity == 20)

        // An empty mapping is the theme's background too.
        #expect(background([String: Any]()) != nil)
    }

    @Test func theDefaultOpacityIsTheFrontends() {
        #expect(DashboardSectionBackground.defaultOpacity == 50)
    }

    private func margins(_ sections: [(Int, Bool)], columns: Int) -> Set<Int> {
        DashboardSectionBackgroundAlignment.sectionsNeedingMargin(
            sections.map { (columnSpan: $0.0, hasBackground: $0.1) },
            columnCount: columns
        )
    }

    @Test func inOneColumnNothingIsMoved() {
        #expect(margins([(1, true), (1, false)], columns: 1).isEmpty)
    }

    @Test func aSectionBesideABackgroundIsMoved() {
        #expect(margins([(1, true), (1, false)], columns: 2) == [1])
        #expect(margins([(1, false), (1, true), (1, false)], columns: 3) == [0, 2])
    }

    @Test func onlyTheRowOfTheBackgroundIsMoved() {
        // Two rows of two: the background is in the second.
        #expect(margins([(1, false), (1, false), (1, true), (1, false)], columns: 2) == [3])
        #expect(margins([(1, false), (1, false)], columns: 2).isEmpty)
    }

    @Test func aWideSectionStartsARowOfItsOwn() {
        // The wide one does not fit beside the first, so the first is alone in its row.
        #expect(margins([(1, false), (2, true), (1, false)], columns: 2).isEmpty)
        // A span wider than the view is the view's width.
        #expect(margins([(5, true), (1, false)], columns: 2).isEmpty)
    }
}
