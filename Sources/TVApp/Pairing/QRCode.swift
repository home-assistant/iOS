import CoreImage.CIFilterBuiltins
import UIKit

/// Draws text as a QR code.
enum QRCode {
    /// The code at one pixel a square, to be scaled up without smoothing.
    static func image(of text: String) -> UIImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        // The lowest: on a screen nothing covers part of it, and fewer squares read from further away.
        filter.correctionLevel = "L"
        guard let output = filter.outputImage,
              let image = CIContext().createCGImage(output, from: output.extent) else {
            return nil
        }
        return UIImage(cgImage: image)
    }
}
