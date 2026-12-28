import SwiftUI

/// Draws a QR code as large as fits, on white whatever is around it: a reader needs the quiet zone.
public struct QRMatrixView: View {
    /// In squares of the code. Less than the four of the standard, which phones do not need.
    private static let quietZone = 2
    private static let cornerRadius: CGFloat = 8

    private let matrix: QRMatrix

    public init(_ matrix: QRMatrix) {
        self.matrix = matrix
    }

    public var body: some View {
        Canvas { context, size in
            let count = CGFloat(matrix.size + 2 * Self.quietZone)
            // Whole pixels, so that no square is blurred or wider than another.
            let pixel = 1 / context.environment.displayScale
            let available = min(size.width, size.height)
            let side = max(pixel, (available / count / pixel).rounded(.down) * pixel)
            let origin = ((available - side * CGFloat(matrix.size)) / 2 / pixel).rounded() * pixel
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
        .background(.white, in: RoundedRectangle(cornerRadius: Self.cornerRadius))
    }
}

#Preview {
    if let matrix = QRMatrix("https://www.home-assistant.io/get-mobile-app") {
        QRMatrixView(matrix)
    }
}
