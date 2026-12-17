import Shared
import UIKit

/// The bell with the number of notifications on it, as one picture.
///
/// Where a phone gathers its bars at the side, a bar's item has to be a label to be gathered with
/// the others, and a bar draws a label's icon without what is laid over it: the count has to be
/// in the picture itself.
enum NativeHomeBellImage {
    private enum Constants {
        static let canvas = CGSize(width: 28, height: 28)
        /// The bell, a glyph's size, at the foot of the canvas so that the count clears it.
        static let glyph = CGRect(x: 0, y: 4, width: 24, height: 24)
        static let badgeHeight: CGFloat = 14
        static let badgePadding: CGFloat = 3.5
        static let fontSize: CGFloat = 10
        /// The most a count says before it is "99+".
        static let largestCount = 99
    }

    /// The count as the badge says it.
    static func text(for count: Int) -> String {
        count > Constants.largestCount ? "\(Constants.largestCount)+" : String(count)
    }

    /// - Parameters:
    ///   - count: how many notifications there are. Nothing is drawn over the bell for none.
    ///   - glyphColor: the colour of the bar's glyphs, which the bell is drawn in.
    static func image(count: Int, glyphColor: UIColor, badgeColor: UIColor, badgeTextColor: UIColor) -> UIImage {
        let image = UIGraphicsImageRenderer(size: Constants.canvas).image { _ in
            MaterialDesignIcons.bellIcon.image(ofSize: Constants.glyph.size, color: glyphColor)
                .draw(in: Constants.glyph)
            guard count > 0 else {
                return
            }
            let text = NSAttributedString(string: text(for: count), attributes: [
                .font: UIFont.monospacedDigitSystemFont(ofSize: Constants.fontSize, weight: .semibold),
                .foregroundColor: badgeTextColor,
            ])
            let textSize = text.size()
            let width = max(Constants.badgeHeight, textSize.width + Constants.badgePadding * 2)
            let badge = CGRect(
                x: Constants.canvas.width - width,
                y: 0,
                width: width,
                height: Constants.badgeHeight
            )
            badgeColor.setFill()
            UIBezierPath(roundedRect: badge, cornerRadius: Constants.badgeHeight / 2).fill()
            text.draw(at: CGPoint(x: badge.midX - textSize.width / 2, y: badge.midY - textSize.height / 2))
        }
        return image.withRenderingMode(.alwaysOriginal)
    }
}
