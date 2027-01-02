#if !os(macOS)
import CarPlay
import Shared

/// What a condensed element of a CarPlay row shows.
struct CarPlayTile: Equatable {
    var icon: MaterialDesignIcons
    /// Compared to the one before, so it can't be a dynamic color: those never equal one another.
    var iconColor: UIColor
    /// Whether the icon is on a tinted circle, which says that selecting the tile does something.
    var hasBackground = true
    var title: String
    var subtitle: String?
    /// SF Symbol shown at the trailing edge; a chevron says that the tile opens another screen.
    var accessorySymbolName: String?

    @available(iOS 26.0, macOS 26.0, *)
    private var image: UIImage {
        icon.carPlayIcon(color: iconColor).carPlayCondensedElementImage(
            iconColor: iconColor,
            hasBackground: hasBackground
        )
    }

    @available(iOS 26.0, macOS 26.0, *)
    func makeElement() -> CPListImageRowItemCondensedElement {
        CPListImageRowItemCondensedElement(
            image: image,
            imageShape: hasBackground ? .circular : .roundedRectangle,
            title: title,
            subtitle: subtitle,
            accessorySymbolName: accessorySymbolName
        )
    }
}
#endif
