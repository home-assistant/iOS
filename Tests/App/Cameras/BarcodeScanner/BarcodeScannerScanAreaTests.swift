import CoreGraphics
@testable import HomeAssistant
import Testing

/// Which part of the camera's picture the scanner's square is over.
struct BarcodeScannerScanAreaTests {
    private let sensor = CGSize(width: 1920, height: 1080)

    private func isClose(_ rect: CGRect?, _ x: CGFloat, _ y: CGFloat, _ width: CGFloat, _ height: CGFloat) -> Bool {
        guard let rect else { return false }
        return zip([rect.minX, rect.minY, rect.width, rect.height], [x, y, width, height])
            .allSatisfy { abs($0 - $1) < 0.001 }
    }

    /// A picture that is exactly as large as the view, with a square in its top left corner: turned back,
    /// it is in another corner for each way the picture is turned.
    @Test(arguments: [
        (0, CGRect(x: 0, y: 0, width: 0.25, height: 0.5)),
        (90, CGRect(x: 0, y: 0.5, width: 0.25, height: 0.5)),
        (180, CGRect(x: 0.75, y: 0.5, width: 0.25, height: 0.5)),
        (270, CGRect(x: 0.75, y: 0, width: 0.25, height: 0.5)),
    ] as [(CGFloat, CGRect)])
    func aCornerIsFoundHoweverThePictureIsTurned(angle: CGFloat, expected: CGRect) {
        let isOnItsSide = angle == 90 || angle == 270
        let area = BarcodeScannerScanArea(
            viewSize: isOnItsSide ? CGSize(width: 100, height: 200) : CGSize(width: 200, height: 100),
            square: CGRect(x: 0, y: 0, width: 50, height: 50)
        )
        let rect = area.rectOfInterest(sensorSize: CGSize(width: 2000, height: 1000), rotationAngle: angle)
        #expect(isClose(rect, expected.minX, expected.minY, expected.width, expected.height))
    }

    /// The sides of the picture are cut off on a phone, which is narrower than it.
    @Test func whatIsCutOffCounts() {
        let area = BarcodeScannerScanArea(
            viewSize: CGSize(width: 390, height: 844),
            square: CGRect(x: 35, y: 262, width: 320, height: 320)
        )
        let rect = area.rectOfInterest(sensorSize: sensor, rotationAngle: 90)
        #expect(isClose(rect, 0.310, 0.163, 0.379, 0.674))
    }

    @Test func aSquareToTheLeftIsLookedForToTheLeft() {
        let area = BarcodeScannerScanArea(
            viewSize: CGSize(width: 960, height: 540),
            square: CGRect(x: 0, y: 110, width: 320, height: 320)
        )
        #expect(isClose(area.rectOfInterest(sensorSize: sensor, rotationAngle: 0), 0, 0.204, 0.333, 0.593))
    }

    @Test func thereIsNoneWithoutASize() {
        let square = CGRect(x: 0, y: 0, width: 320, height: 320)
        let noView = BarcodeScannerScanArea(viewSize: .zero, square: square)
        #expect(noView.rectOfInterest(sensorSize: sensor, rotationAngle: 90) == nil)
        let noSensor = BarcodeScannerScanArea(viewSize: CGSize(width: 390, height: 844), square: square)
        #expect(noSensor.rectOfInterest(sensorSize: .zero, rotationAngle: 90) == nil)
    }
}
