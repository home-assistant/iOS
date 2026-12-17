import CoreGraphics
@testable import HADesignSystem
import SwiftUI
import Testing

/// Reading the `d` of an SVG path, as the frontend's illustrations write it.
struct SVGPathTests {
    @Test func absoluteAndRelativeLinesEndWhereTheySay() {
        let path = Path(svgPath: "M1 2 L4 6 l1-1 H10 v3 h-2 V0 z")
        #expect(path.boundingRect == CGRect(x: 1, y: 0, width: 9, height: 8))
    }

    @Test func numbersThatRunTogetherAreToldApart() {
        var scanner = SVGPathScanner("1.5-2.25.5,3e1 -4E-1")
        #expect(scanner.number() == 1.5)
        #expect(scanner.number() == -2.25)
        #expect(scanner.number() == 0.5)
        #expect(scanner.number() == 30)
        #expect(scanner.number() == -0.4)
        let isAtEnd = scanner.isAtEnd
        #expect(isAtEnd)
    }

    @Test func pairsAfterAMoveAreLines() {
        let path = Path(svgPath: "m1 1 2 0 0 2")
        #expect(path.boundingRect == CGRect(x: 1, y: 1, width: 2, height: 2))
    }

    @Test func aSmoothCurveMirrorsTheControlPointBeforeIt() {
        let smooth = Path(svgPath: "M0 0 C0 10 10 10 10 0 S20 -10 20 0")
        let spelled = Path(svgPath: "M0 0 C0 10 10 10 10 0 C10 -10 20 -10 20 0")
        #expect(smooth.boundingRect == spelled.boundingRect)
    }

    @Test func everyIllustrationIsReadToItsEndInsideItsBox() {
        let all = [
            HAWeatherStatePaths.sun, HAWeatherStatePaths.moon, HAWeatherStatePaths.smallDisc,
            HAWeatherStatePaths.cloudBack, HAWeatherStatePaths.cloudFront, HAWeatherStatePaths.lightning,
        ] + HAWeatherStatePaths.rain + HAWeatherStatePaths.pouring + HAWeatherStatePaths.wind
            + HAWeatherStatePaths.snow
        let box = CGRect(x: 0, y: 0, width: 17, height: 17)
        for data in all {
            let bounds = Path(svgPath: data).boundingRect
            #expect(!bounds.isEmpty)
            #expect(box.insetBy(dx: -0.5, dy: -0.5).contains(bounds))
        }
    }

    @Test func aCommandItDoesNotKnowEndsThePath() {
        #expect(
            Path(svgPath: "M0 0 L5 5 A1 1 0 0 0 9 9 L20 20")
                .boundingRect == CGRect(x: 0, y: 0, width: 5, height: 5)
        )
    }
}
