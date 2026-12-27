import HADevicePairing
import Shared
import SwiftUI

/// A QR code as large as fits, on white whatever is around it: a reader needs the quiet zone.
struct WatchQRCodeView: View {
    let matrix: QRMatrix

    /// In squares of the code. Less than the four of the standard, which phones do not need.
    private static let quietZone = 2

    var body: some View {
        Canvas(rendersAsynchronously: false) { context, size in
            let count = CGFloat(matrix.size + 2 * Self.quietZone)
            // Whole pixels, so that no square is blurred or wider than another.
            let pixel = 1 / context.environment.displayScale
            let side = max(pixel, (min(size.width, size.height) / count / pixel).rounded(.down) * pixel)
            let margin = (min(size.width, size.height) - side * CGFloat(matrix.size)) / 2
            let origin = (margin / pixel).rounded() * pixel
            var squares = Path()
            for row in 0 ..< matrix.size {
                for column in 0 ..< matrix.size where matrix[row, column] {
                    squares.addRect(CGRect(
                        x: origin + CGFloat(column) * side,
                        y: origin + CGFloat(row) * side,
                        width: side,
                        height: side
                    ))
                }
            }
            context.fill(squares, with: .color(.black), style: FillStyle(antialiased: false))
        }
        .aspectRatio(1, contentMode: .fit)
        .background(.white, in: RoundedRectangle(cornerRadius: DesignSystem.CornerRadius.one))
        .accessibilityElement()
        .accessibilityLabel(Text(verbatim: L10n.Watch.SignIn.Code.label))
        .accessibilityAddTraits(.isImage)
    }
}

#Preview {
    if let matrix = QRMatrix("https://www.home-assistant.io/get-mobile-app") {
        WatchQRCodeView(matrix: matrix)
    }
}
