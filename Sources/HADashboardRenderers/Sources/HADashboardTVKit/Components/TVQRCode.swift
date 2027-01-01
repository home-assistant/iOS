#if os(tvOS)
import CoreImage.CIFilterBuiltins
import UIKit

/// Draws a QR code, one pixel to a square: it is to be scaled without smoothing.
enum TVQRCode {
    static func image(of text: String) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        guard let output = filter.outputImage,
              let image = CIContext().createCGImage(output, from: output.extent) else {
            return nil
        }
        return UIImage(cgImage: image)
    }
}
#endif
