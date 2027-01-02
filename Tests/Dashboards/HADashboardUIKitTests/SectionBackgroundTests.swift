@testable import HADashboardUIKit
import Testing

/// A section's configured background, against the frontend's `section.ts` and
/// `sections-background-alignment.ts`.
struct SectionBackgroundTests {
    private func background(_ value: HADashboardValue) -> HADashboardSectionBackground? {
        HADashboardParser.view(from: ["type": "sections", "sections": [["background": value]]])
            .sections.first?.background
    }

    @Test func aSectionAsksForTheThemesBackgroundOrItsOwn() {
        #expect(background(false) == nil)
        #expect(background(true) == HADashboardSectionBackground())
        #expect(background(["color": "red", "opacity": 20]) == HADashboardSectionBackground(color: "red", opacity: 20))
    }

    @Test func theBackgroundIsPaintedAtItsOpacityOrTheFrontendsDefault() {
        #expect(HADashboardSectionBackground.defaultOpacity == 50)
        #expect(HADashboardSectionBackground().fillOpacity == 0.5)
        #expect(HADashboardSectionBackground(opacity: 20).fillOpacity == 0.2)
        // An opacity out of range is the nearest one in it.
        #expect(HADashboardSectionBackground(opacity: 250).fillOpacity == 1)
        #expect(HADashboardSectionBackground(opacity: -5).fillOpacity == 0)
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
