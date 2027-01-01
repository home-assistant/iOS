import SwiftUI
import UIKit

extension RegistriesPreviewFixtures {
    /// A picture wider than it is tall, to crop.
    static let picture: UIImage = {
        let size = CGSize(width: 1200, height: 800)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        return UIGraphicsImageRenderer(size: size, format: format).image { context in
            UIColor(red: 0.55, green: 0.78, blue: 0.92, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: size))
            UIColor(red: 0.36, green: 0.62, blue: 0.36, alpha: 1).setFill()
            context.fill(CGRect(x: 0, y: 520, width: 1200, height: 280))
            UIColor(red: 0.98, green: 0.82, blue: 0.35, alpha: 1).setFill()
            context.cgContext.fillEllipse(in: CGRect(x: 480, y: 220, width: 240, height: 240))
        }
    }()
}
