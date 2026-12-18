import UIKit

/// Lays icon images out in rows for a snapshot, each centred in a cell of its own.
enum IconGrid {
    /// Fixed so the references are the same size on every simulator, whatever its screen scale.
    private static let scale: CGFloat = 2
    private static let backdrop = UIColor(red: 0.9, green: 0.9, blue: 0.9, alpha: 1)

    /// - Parameters:
    ///   - rows: the images of each row, left to right.
    ///   - cellSide: the side of every cell; images larger than that are drawn as they are and overlap.
    ///   - showsBounds: draws a grey square under each image, so its size and insets are visible.
    static func image(
        rows: [[UIImage]],
        cellSide: CGFloat,
        background: UIColor = .white,
        showsBounds: Bool = false
    ) -> UIImage {
        let columns = rows.map(\.count).max() ?? 0
        let size = CGSize(width: CGFloat(columns) * cellSide, height: CGFloat(rows.count) * cellSide)
        let format = UIGraphicsImageRendererFormat()
        format.scale = scale
        format.opaque = true
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            background.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            for (row, images) in rows.enumerated() {
                for (column, image) in images.enumerated() {
                    let origin = CGPoint(
                        x: CGFloat(column) * cellSide + (cellSide - image.size.width) / 2,
                        y: CGFloat(row) * cellSide + (cellSide - image.size.height) / 2
                    )
                    let frame = CGRect(origin: origin, size: image.size)
                    if showsBounds {
                        backdrop.setFill()
                        context.fill(frame)
                    }
                    image.draw(in: frame)
                }
            }
        }
    }
}
