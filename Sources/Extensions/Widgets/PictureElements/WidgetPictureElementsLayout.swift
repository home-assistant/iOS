import Foundation
import HADashboardRuntimeKit
import Shared

/// The parts of a `picture-elements` card a widget can show.
struct WidgetPictureElementsLayout: Codable, Equatable {
    var imagePath: String
    var layers: [WidgetPictureElementsLayer]
    var controls: [WidgetPictureElementsControl]

    /// Every entity whose state changes what the widget draws.
    var entityIds: [String] {
        Set(layers.compactMap(\.entityId) + controls.map(\.entityId)).sorted()
    }
}

extension WidgetPictureElementsLayout {
    /// `nil` when the card has no still picture as its background. A camera or an entity's picture
    /// is shown in place of `image` when the card has both.
    init?(card: HADashboardPictureElementsCard) {
        guard card.cameraImage == nil, card.imageEntity == nil,
              let imagePath = card.image?.source.flatMap(Self.downloadablePath) else { return nil }
        self.init(
            imagePath: imagePath,
            layers: card.elements.compactMap(Self.layer),
            controls: card.elements.compactMap(Self.control)
        )
    }

    private static func layer(_ element: HADashboardElement) -> WidgetPictureElementsLayer? {
        guard element.kind == .image, let position = position(of: element) else { return nil }
        let style = PictureElementStyle(element.style)
        guard case let .fraction(width)? = style.width, width > 0 else { return nil }
        let imagePaths = (element.stateImage?.objectValue ?? [:])
            .compactMapValues { $0.stringValue.map(downloadablePath) }
        let layer = WidgetPictureElementsLayer(
            entityId: element.entity,
            imagePaths: Dictionary(
                imagePaths.map { ($0.key.lowercased(), $0.value) },
                uniquingKeysWith: { first, _ in first }
            ),
            defaultImagePath: element.image?.source.flatMap(downloadablePath),
            position: position,
            anchor: CGPoint(x: style.anchorX, y: style.anchorY),
            width: width,
            blendMode: element.style["mix-blend-mode"],
            opacity: element.style["opacity"].flatMap { Double($0) }
        )
        let hasPicture = layer.defaultImagePath != nil || layer.imagePaths.values.contains { $0 != nil }
        return hasPicture ? layer : nil
    }

    private static func control(_ element: HADashboardElement) -> WidgetPictureElementsControl? {
        guard [.stateIcon, .stateBadge, .stateLabel].contains(element.kind),
              let entityId = element.entity,
              let action = action(of: element),
              let position = position(of: element) else { return nil }
        return .init(
            id: element.id,
            entityId: entityId,
            name: element.title ?? element.name,
            icon: element.icon,
            position: position,
            action: action
        )
    }

    private static func action(of element: HADashboardElement) -> WidgetPictureElementsControlAction? {
        switch element.tapAction {
        case HADashboardAction.none?:
            return nil
        case .toggle?:
            return .toggle
        case .moreInfo?, nil:
            return .openEntity
        default:
            return .other
        }
    }

    private static func position(of element: HADashboardElement) -> CGPoint? {
        let style = PictureElementStyle(element.style)
        guard case let .fraction(left)? = style.left, case let .fraction(top)? = style.top else { return nil }
        return CGPoint(x: left, y: top)
    }

    /// Inline pictures are how dashboards spell "nothing to show in this state".
    private static func downloadablePath(_ path: String) -> String? {
        path.hasPrefix("data:") || path.isEmpty ? nil : path
    }
}
