#if os(tvOS)
@testable import HADashboardTVKit
import SwiftUI
import Testing

struct TVPageBackgroundTests {
    private let page = CGSize(width: 1920, height: 1080)

    private func layer(
        _ size: ThemeBackgroundSize,
        x: Double = 0.5,
        y: Double = 0.5,
        repeats: Bool = false
    ) -> ThemeBackgroundLayer {
        ThemeBackgroundLayer(
            content: .picture("/local/wall.jpg"),
            size: size,
            position: ThemeBackgroundPosition(x: x, y: y),
            repeats: repeats
        )
    }

    @Test func aPictureIsAsLargeAsItIsAskedToBe() {
        let square = CGSize(width: 1000, height: 1000)
        #expect(layer(.cover).tiles(of: square, on: page) == [CGRect(x: 0, y: -420, width: 1920, height: 1920)])
        #expect(layer(.contain).tiles(of: square, on: page) == [CGRect(x: 420, y: 0, width: 1080, height: 1080)])
        #expect(layer(.auto).tiles(of: square, on: page) == [CGRect(x: 460, y: 40, width: 1000, height: 1000)])
        #expect(layer(.stretch).tiles(of: square, on: page) == [CGRect(origin: .zero, size: page)])
    }

    @Test func aPictureIsWhereItIsAskedToBe() {
        let small = CGSize(width: 200, height: 100)
        #expect(layer(.auto, x: 0, y: 0).tiles(of: small, on: page).first?.origin == .zero)
        #expect(layer(.auto, x: 1, y: 1).tiles(of: small, on: page).first?.origin == CGPoint(x: 1720, y: 980))
    }

    @Test func aPictureThatRepeatsCoversThePage() {
        let small = CGSize(width: 500, height: 500)
        for position in [0, 0.5, 1] {
            let tiles = layer(.auto, x: position, y: position, repeats: true).tiles(of: small, on: page)
            let all = tiles.reduce(CGRect.null) { $0.union($1) }
            #expect(all.contains(CGRect(origin: .zero, size: page)))
            #expect(Set(tiles.map(\.origin.x)).count * Set(tiles.map(\.origin.y)).count == tiles.count)
        }
        // One this small is drawn once rather than a million times.
        #expect(layer(.auto, repeats: true).tiles(of: CGSize(width: 1, height: 1), on: page).count == 1)
        #expect(layer(.auto).tiles(of: .zero, on: page).isEmpty)
    }

    /// Each blur is gone before the weaker one under it, so that the picture comes into focus little by little.
    @Test func aPictureIsSharperFurtherDown() {
        let steps = TVBlurredBackgroundView.steps
        #expect(steps.map(\.radius) == steps.map(\.radius).sorted())
        #expect(steps.map(\.fadesTo) == steps.map(\.fadesTo).sorted(by: >))
        #expect(steps.map(\.fadesFrom) == steps.map(\.fadesFrom).sorted(by: >))
        #expect(steps.allSatisfy { $0.fadesFrom < $0.fadesTo && $0.fadesTo < 1 })
    }

    @Test func aGradientRunsAsInCSS() {
        let down = ThemeGradient.line(at: 180, in: page)
        #expect(abs(down.start.x - 960) < 0.001)
        #expect(abs(down.start.y) < 0.001)
        #expect(abs(down.end.y - 1080) < 0.001)
        let right = ThemeGradient.line(at: 90, in: page)
        #expect(abs(right.start.x) < 0.001)
        #expect(abs(right.end.x - 1920) < 0.001)
    }
}
#endif
