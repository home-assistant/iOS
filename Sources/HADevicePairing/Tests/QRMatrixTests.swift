import CoreGraphics
@testable import HADevicePairing
import SwiftUI
import Testing
import Vision

struct QRMatrixTests {
    /// What the system's own reader makes of the code.
    private func read(_ matrix: QRMatrix) throws -> String? {
        let scale = 6, border = 4
        let side = (matrix.size + 2 * border) * scale
        let context = try #require(CGContext(
            data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
            space: CGColorSpaceCreateDeviceGray(), bitmapInfo: CGImageAlphaInfo.none.rawValue
        ))
        context.setFillColor(gray: 1, alpha: 1)
        context.fill(CGRect(x: 0, y: 0, width: side, height: side))
        context.setFillColor(gray: 0, alpha: 1)
        for row in 0 ..< matrix.size {
            for column in 0 ..< matrix.size where matrix[row, column] {
                context.fill(CGRect(
                    x: (column + border) * scale,
                    y: side - (row + border + 1) * scale,
                    width: scale,
                    height: scale
                ))
            }
        }
        return try read(#require(context.makeImage()))
    }

    private func read(_ image: CGImage) throws -> String? {
        let request = VNDetectBarcodesRequest()
        request.symbologies = [.qr]
        try VNImageRequestHandler(cgImage: image).perform([request])
        return request.results?.first?.payloadStringValue
    }

    /// One of each version, and the fullest there is.
    @Test(arguments: [(5, 21), (32, 25), (53, 29), (78, 33), (106, 37), (130, 41), (134, 41)])
    func isReadBack(length: Int, size: Int) throws {
        let text = String((0 ..< length).map { Character(UnicodeScalar(UInt8(97 + $0 * 7 % 26))) })
        let matrix = try #require(QRMatrix(text))
        #expect(matrix.size == size)
        let read = try read(matrix)
        #expect(read == text)
    }

    /// As the watch draws it: the smallest one has 118 points for it, at 2 pixels a point.
    @MainActor @Test(arguments: [118, 154, 190])
    func theViewIsReadBack(side: CGFloat) throws {
        let link = try #require(WatchPairingReceiver().offer.url?.absoluteString)
        let matrix = try #require(QRMatrix(link))
        let renderer = ImageRenderer(
            content: QRMatrixView(matrix).frame(width: side, height: side).padding()
                .background(.black).environment(\.displayScale, 2)
        )
        renderer.scale = 2
        let read = try read(#require(renderer.cgImage))
        #expect(read == link)
    }

    @Test func aTextThatIsTooLongHasNoCode() {
        #expect(QRMatrix(String(repeating: "a", count: 135)) == nil)
    }

    @Test func anOfferIsReadBack() throws {
        for _ in 0 ..< 20 {
            let offer = WatchPairingReceiver().offer
            let link = try #require(offer.url)
            #expect(link.absoluteString.utf8.count == 130)
            let matrix = try #require(QRMatrix(link.absoluteString))
            let read = try read(matrix)
            let text = try #require(read)
            let scanned = try WatchPairingOffer(url: #require(URL(string: text)))
            #expect(scanned == offer)
        }
    }
}
