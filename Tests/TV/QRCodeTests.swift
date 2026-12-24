import CoreImage
import Testing
@testable import TVApp
import UIKit

struct QRCodeTests {
    @Test func aScannerReadsBackWhatWasWritten() throws {
        let link = "https://www.home-assistant.io/get-mobile-app#pair-device?v=1&h=192.168.1.20&p=5000"
        let image = try #require(QRCode.image(of: link)?.cgImage)
        let scale = CGAffineTransform(scaleX: 10, y: 10)
        let detector = try #require(CIDetector(ofType: CIDetectorTypeQRCode, context: nil))
        let canvas = CIImage(color: .white).cropped(to: CGRect(
            x: -50,
            y: -50,
            width: image.width * 10 + 100,
            height: image.height * 10 + 100
        ))
        let code = CIImage(cgImage: image).samplingNearest().transformed(by: scale).composited(over: canvas)
        let read = detector.features(in: code).compactMap { ($0 as? CIQRCodeFeature)?.messageString }
        #expect(read == [link])
    }
}
