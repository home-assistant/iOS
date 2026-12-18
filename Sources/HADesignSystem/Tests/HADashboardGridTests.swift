#if os(iOS)
@testable import HADesignSystem
import SwiftUI
import Testing
import UIKit

/// Where ``HADashboardGrid`` puts each card, against where the CSS grid of `hui-grid-section` puts
/// it. The cards are measured after a real layout pass, because the placement rules (wrap when a
/// card does not fit, never move back to fill a gap, a row as tall as its tallest card) are the
/// part a picture of plausible tiles does not check.
@MainActor
struct HADashboardGridTests {
    /// Twelve columns of 20 pt with 8 pt between them: 12 × 20 + 11 × 8.
    private static let width: CGFloat = 328

    /// Collects the frame of every tagged child in the grid's coordinate space.
    private final class FrameRecorder {
        var frames: [String: CGRect] = [:]
    }

    private static let space = "grid"

    @Test func cardsFillRowsLeftToRightAndWrapWhenTheyDoNotFit() throws {
        let frames = try layOut(expecting: 4) { record in
            HADashboardGrid {
                cell("a", columns: 6, rows: 1, record: record)
                cell("b", columns: 6, rows: 1, record: record)
                cell("c", columns: 8, rows: 2, record: record)
                // Four columns are left beside "c", too few for six, and nothing is moved back to
                // use them: "d" goes below "c" rather than into the gap.
                cell("d", columns: 6, rows: 1, record: record)
            }
        }
        #expect(frames["a"] == CGRect(x: 0, y: 0, width: 160, height: 56))
        #expect(frames["b"] == CGRect(x: 168, y: 0, width: 160, height: 56))
        #expect(frames["c"] == CGRect(x: 0, y: 64, width: 216, height: 120))
        #expect(frames["d"] == CGRect(x: 0, y: 192, width: 160, height: 56))
        // As tall as its four rows and the three gaps between them, and no taller.
        #expect(frames[Self.space]?.size == CGSize(width: Self.width, height: 248))
    }

    /// A card that asks for no rows is as tall as its content, and its row grows to hold it.
    @Test func aRowIsAsTallAsItsTallestCard() throws {
        let frames = try layOut(expecting: 3) { record in
            HADashboardGrid {
                Color.clear
                    .frame(height: 100)
                    .haDashboardGridCell(columns: 6, rows: nil)
                    .modifier(Record(id: "tall", record: record))
                cell("tile", columns: 6, rows: 1, record: record)
                cell("next", columns: 12, rows: 1, record: record)
            }
        }
        #expect(frames["tall"] == CGRect(x: 0, y: 0, width: 160, height: 100))
        #expect(frames["tile"] == CGRect(x: 168, y: 0, width: 160, height: 56))
        #expect(frames["next"]?.minY == 108)
    }

    /// No columns asked for is the whole width, and more than the grid has is clamped to it.
    @Test func aCardIsNeverWiderThanTheGrid() throws {
        let frames = try layOut(expecting: 2) { record in
            HADashboardGrid {
                cell("whole", columns: nil, rows: 1, record: record)
                cell("tooWide", columns: 40, rows: 1, record: record)
            }
        }
        #expect(frames["whole"] == CGRect(x: 0, y: 0, width: Self.width, height: 56))
        #expect(frames["tooWide"] == CGRect(x: 0, y: 64, width: Self.width, height: 56))
    }

    // MARK: - Helpers

    private func cell(_ id: String, columns: Int?, rows: Int?, record: FrameRecorder) -> some View {
        Color.clear
            .haDashboardGridCell(columns: columns, rows: rows)
            .modifier(Record(id: id, record: record))
    }

    /// Reports the frame of what it modifies, in the grid's coordinate space.
    private struct Record: ViewModifier {
        let id: String
        let record: FrameRecorder

        func body(content: Content) -> some View {
            content.background(
                GeometryReader { proxy in
                    Color.clear
                        .onAppear { record.frames[id] = proxy.frame(in: .named(HADashboardGridTests.space)) }
                }
            )
        }
    }

    /// Lays `content` out at ``width`` in a window and returns the frames of its `count` children,
    /// with the grid's own under ``space``. Only the grid's size is meaningful: it is measured from
    /// outside its own coordinate space, so its origin is where the window put it.
    private func layOut(
        expecting count: Int,
        @ViewBuilder _ content: (FrameRecorder) -> some View
    ) throws -> [String: CGRect] {
        let record = FrameRecorder()
        let root = content(record)
            .coordinateSpace(name: Self.space)
            .modifier(Record(id: Self.space, record: record))
            .frame(width: Self.width)
            .fixedSize(horizontal: false, vertical: true)
            .frame(maxHeight: .infinity, alignment: .top)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: Self.width, height: 1000))
        let controller = UIHostingController(rootView: root)
        window.rootViewController = controller
        window.isHidden = false
        defer { window.isHidden = true }
        controller.view.layoutIfNeeded()

        // Children report on appear, which lands on a later turn of the run loop.
        let deadline = Date().addingTimeInterval(30)
        while record.frames.count < count + 1, Date() < deadline {
            RunLoop.main.run(until: Date().addingTimeInterval(0.01))
        }
        try #require(record.frames.count == count + 1, "only \(record.frames.keys.sorted()) appeared")
        return record.frames
    }
}
#endif
