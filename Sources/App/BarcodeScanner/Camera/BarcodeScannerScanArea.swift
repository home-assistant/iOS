import CoreGraphics

/// Where on the screen a code is looked for: the square of the scanner, over a camera picture that fills
/// the view.
struct BarcodeScannerScanArea: Equatable {
    static let wholePicture = CGRect(x: 0, y: 0, width: 1, height: 1)

    let viewSize: CGSize
    let square: CGRect

    /// The square as a part of the camera's own picture, for `AVCaptureMetadataOutput.rectOfInterest`.
    ///
    /// - Parameters:
    ///   - sensorSize: The size of the picture as the camera takes it, before it is turned upright.
    ///   - rotationAngle: How far it is turned clockwise to be upright: 0, 90, 180 or 270.
    /// - Returns: The part, from 0 to 1 along each side of the unturned picture. `nil` when there is none.
    func rectOfInterest(sensorSize: CGSize, rotationAngle: CGFloat) -> CGRect? {
        guard viewSize.width > 0, viewSize.height > 0, sensorSize.width > 0, sensorSize.height > 0 else {
            return nil
        }
        let isOnItsSide = !Int(rotationAngle).isMultiple(of: 180)
        let upright = isOnItsSide ? CGSize(width: sensorSize.height, height: sensorSize.width) : sensorSize
        // The picture fills the view, so what does not fit is cut off evenly on both sides.
        let scale = max(viewSize.width / upright.width, viewSize.height / upright.height)
        let shown = CGSize(width: upright.width * scale, height: upright.height * scale)
        let part = CGRect(
            x: (square.minX + (shown.width - viewSize.width) / 2) / shown.width,
            y: (square.minY + (shown.height - viewSize.height) / 2) / shown.height,
            width: square.width / shown.width,
            height: square.height / shown.height
        )
        let turnedBack = switch Int(rotationAngle) {
        case 90: CGRect(x: part.minY, y: 1 - part.maxX, width: part.height, height: part.width)
        case 180: CGRect(x: 1 - part.maxX, y: 1 - part.maxY, width: part.width, height: part.height)
        case 270: CGRect(x: 1 - part.maxY, y: part.minX, width: part.height, height: part.width)
        default: part
        }
        let visible = turnedBack.intersection(Self.wholePicture)
        return visible.isEmpty ? nil : visible
    }
}
