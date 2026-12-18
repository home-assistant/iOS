import UIKit

/// Reads back what an icon image painted, for the tests that check drawing without a reference
/// image.
enum ImageInk {
    /// The pixels of an image as RGBA bytes, row by row.
    static func pixels(of image: UIImage) -> (bytes: [UInt8], width: Int, height: Int)? {
        guard let cgImage = image.cgImage else { return nil }
        let width = cgImage.width
        let height = cgImage.height
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        let drawn = bytes.withUnsafeMutableBytes { buffer -> Bool in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: width,
                height: height,
                bitsPerComponent: 8,
                bytesPerRow: width * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else {
                return false
            }
            context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
            return true
        }
        return drawn ? (bytes, width, height) : nil
    }

    /// How many pixels are not fully transparent.
    static func inkedPixels(of image: UIImage) -> Int {
        guard let pixels = pixels(of: image) else { return 0 }
        return stride(from: 3, to: pixels.bytes.count, by: 4).filter { pixels.bytes[$0] > 0 }.count
    }

    /// The colour of the most opaque pixel, as red, green and blue from 0 to 255, un-premultiplied.
    static func strongestColor(of image: UIImage) -> (red: Int, green: Int, blue: Int)? {
        guard let pixels = pixels(of: image) else { return nil }
        let alphas = stride(from: 3, to: pixels.bytes.count, by: 4)
        guard let index = alphas.max(by: { pixels.bytes[$0] < pixels.bytes[$1] }), pixels.bytes[index] > 0 else {
            return nil
        }
        let alpha = Int(pixels.bytes[index])
        func channel(_ offset: Int) -> Int {
            Int(pixels.bytes[index - 3 + offset]) * 255 / alpha
        }
        return (channel(0), channel(1), channel(2))
    }
}
