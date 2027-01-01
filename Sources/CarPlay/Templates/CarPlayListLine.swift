#if !os(macOS)
import CarPlay
import Shared

/// A line of a CarPlay list which only tells CarPlay about what changed.
///
/// Everything set on a `CPListItem` is sent to the display, its image compressed on the main thread,
/// also when it is what the line already shows.
final class CarPlayListLine {
    struct Content: Equatable {
        var title: String
        var subtitle: String?
        var icon: MaterialDesignIcons?
        /// Compared to the one before, so it can't be a dynamic color: those never equal one another.
        var iconColor: UIColor?
        var accessoryType: CPListItemAccessoryType = .none
    }

    let item = CPListItem(text: nil, detailText: nil)
    private var content: Content?

    func show(_ newContent: Content) {
        guard newContent != content else { return }
        if content?.title != newContent.title {
            item.setText(newContent.title)
        }
        if content?.subtitle != newContent.subtitle {
            item.setDetailText(newContent.subtitle)
        }
        if content?.icon != newContent.icon || content?.iconColor != newContent.iconColor {
            item.setImage(newContent.icon?.carPlayIcon(color: newContent.iconColor))
        }
        if item.accessoryType != newContent.accessoryType {
            item.accessoryType = newContent.accessoryType
        }
        content = newContent
    }
}
#endif
