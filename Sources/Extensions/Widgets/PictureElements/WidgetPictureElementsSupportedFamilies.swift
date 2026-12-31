import Shared
import WidgetKit

enum WidgetPictureElementsSupportedFamilies {
    static var families: [WidgetFamily] {
        [.systemMedium, .systemLarge] + WidgetFamily.extraLarges
    }
}
