import CarPlay
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing
import UIKit

/// `.sharedState`: every icon drawn for CarPlay reads the scale of its display.
@Suite(.sharedState)
@MainActor
struct CarPlayDisplayTests {
    private func pixels(_ image: UIImage) -> CGFloat {
        CGFloat(image.cgImage?.width ?? 0) / image.size.width
    }

    @Test(arguments: [CGFloat(1), 2, 3])
    func iconsHaveThePixelsOfTheDisplay(scale: CGFloat) {
        defer { CarPlayDisplay.connect(scale: 0) }
        CarPlayDisplay.connect(scale: scale)

        let icon = MaterialDesignIcons.lightbulbIcon.carPlayIcon(color: .red)
        #expect(icon.size == CPListItem.maximumImageSize)
        #expect(abs(pixels(icon) - scale) < 0.05)
        if #available(iOS 26.0, *) {
            let tile = icon.carPlayCondensedElementImage(iconColor: .red)
            #expect(tile.size == CPListImageRowItemCondensedElement.maximumImageSize)
            #expect(abs(pixels(tile) - scale) < 0.05)
        }
    }

    @Test func aDisplayWithoutAScaleLeavesThePhones() {
        defer { CarPlayDisplay.connect(scale: 0) }
        CarPlayDisplay.connect(scale: 0)
        #expect(CarPlayDisplay.scale == nil)
        #expect(CarPlayDisplay.scaleOrDefault == UIGraphicsImageRendererFormat.preferred().scale)
    }
}
