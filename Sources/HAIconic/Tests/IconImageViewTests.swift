#if os(iOS)
import HAIconic
import Testing
import UIKit

/// An image view that draws its icon at its own size, as a template the view's tint colours.
@MainActor
struct IconImageViewTests {
    init() {
        MaterialDesignIcons.register()
    }

    @Test func theIconIsDrawnAtTheViewsSize() throws {
        let view = IconImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        view.iconDrawable = MaterialDesignIcons.lightbulbIcon
        let image = try #require(view.image)
        #expect(image.size == CGSize(width: 40, height: 40))
        #expect(image.renderingMode == .alwaysTemplate)
    }

    @Test func theIconIsRedrawnWhenTheViewIsResized() throws {
        let view = IconImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        view.iconDrawable = MaterialDesignIcons.lightbulbIcon
        view.frame = CGRect(x: 10, y: 10, width: 64, height: 32)
        let image = try #require(view.image)
        #expect(image.size == CGSize(width: 64, height: 32))
    }

    @Test func nothingIsDrawnWithoutAFrame() {
        let view = IconImageView(frame: .zero)
        view.iconDrawable = MaterialDesignIcons.lightbulbIcon
        #expect(view.image == nil)
    }

    @Test func anIconSetBeforeTheFrameIsDrawnOnceThereIsOne() {
        let view = IconImageView(frame: .zero)
        view.iconDrawable = MaterialDesignIcons.lightbulbIcon
        view.frame = CGRect(x: 0, y: 0, width: 24, height: 24)
        #expect(view.image?.size == CGSize(width: 24, height: 24))
    }

    @Test func removingTheIconClearsTheImage() {
        let view = IconImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        view.iconDrawable = MaterialDesignIcons.lightbulbIcon
        view.iconDrawable = nil
        #expect(view.image == nil)
    }

    @Test func layingOutKeepsTheIcon() {
        let view = IconImageView(frame: CGRect(x: 0, y: 0, width: 40, height: 40))
        view.iconDrawable = MaterialDesignIcons.thermometerIcon
        view.layoutSubviews()
        #expect(view.image?.size == CGSize(width: 40, height: 40))
    }
}
#endif
