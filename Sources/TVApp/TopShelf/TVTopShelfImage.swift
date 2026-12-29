import Shared
import TVServices
import UIKit

/// Draws what the Top Shelf shows for an area: its picture, or its icon when it has none, and its name,
/// which tvOS only writes under the one that has focus.
enum TVTopShelfImage {
    /// The size the Top Shelf shows a square item at.
    static let size = TVTopShelfSectionedContent.imageSize(for: .square)

    private static let blue = [
        UIColor(red: 0.09, green: 0.74, blue: 0.95, alpha: 1),
        UIColor(red: 0, green: 0.42, blue: 0.65, alpha: 1),
    ]
    /// What keeps the name readable over a picture.
    private static let shade = [UIColor.clear, UIColor.black.withAlphaComponent(0.7)]

    static func data(name: String, picture: UIImage?, icon: String?) -> Data {
        let format = UIGraphicsImageRendererFormat()
        format.scale = 2
        format.opaque = true
        format.preferredRange = .standard
        let bounds = CGRect(origin: .zero, size: size)
        return UIGraphicsImageRenderer(bounds: bounds, format: format)
            .jpegData(withCompressionQuality: 0.85) { context in
                if let picture, picture.size.width > 0, picture.size.height > 0 {
                    draw(picture, filling: bounds)
                    let half = bounds.divided(atDistance: bounds.height / 2, from: .maxYEdge).slice
                    draw(shade, in: half, to: CGPoint(x: half.minX, y: half.maxY), context: context.cgContext)
                } else {
                    draw(blue, in: bounds, to: CGPoint(x: bounds.maxX, y: bounds.maxY), context: context.cgContext)
                    draw(MaterialDesignIcons(serversideValueNamed: icon ?? "", fallback: .textureBoxIcon), in: bounds)
                }
                draw(name, in: bounds)
            }
    }

    private static func draw(_ picture: UIImage, filling bounds: CGRect) {
        let scale = max(bounds.width / picture.size.width, bounds.height / picture.size.height)
        let size = CGSize(width: picture.size.width * scale, height: picture.size.height * scale)
        picture.draw(in: CGRect(
            x: bounds.midX - size.width / 2,
            y: bounds.midY - size.height / 2,
            width: size.width,
            height: size.height
        ))
    }

    /// Draws a gradient from the top left of the bounds.
    private static func draw(_ colors: [UIColor], in bounds: CGRect, to end: CGPoint, context: CGContext) {
        guard let gradient = CGGradient(
            colorsSpace: CGColorSpace(name: CGColorSpace.sRGB),
            colors: colors.map(\.cgColor) as CFArray,
            locations: nil
        ) else {
            return
        }
        context.drawLinearGradient(gradient, start: bounds.origin, end: end, options: [])
    }

    private static func draw(_ icon: MaterialDesignIcons, in bounds: CGRect) {
        let side = bounds.height * 0.4
        icon.image(ofSize: CGSize(width: side, height: side), color: .white).draw(in: CGRect(
            x: bounds.midX - side / 2,
            y: bounds.height * 0.4 - side / 2,
            width: side,
            height: side
        ))
    }

    /// At the bottom, on two lines at most.
    private static func draw(_ name: String, in bounds: CGRect) {
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        style.lineBreakMode = .byWordWrapping
        let font = UIFont.systemFont(ofSize: bounds.height * 0.1, weight: .semibold)
        let text = NSAttributedString(string: name, attributes: [
            .font: font,
            .foregroundColor: UIColor.white,
            .paragraphStyle: style,
        ])
        let options: NSStringDrawingOptions = [.usesLineFragmentOrigin, .truncatesLastVisibleLine]
        let inset = bounds.height * 0.07
        let room = CGSize(width: bounds.width - inset * 2, height: ceil(font.lineHeight * 2))
        let height = min(room.height, ceil(text.boundingRect(with: room, options: options, context: nil).height))
        text.draw(
            with: CGRect(x: inset, y: bounds.maxY - inset - height, width: room.width, height: height),
            options: options,
            context: nil
        )
    }
}
