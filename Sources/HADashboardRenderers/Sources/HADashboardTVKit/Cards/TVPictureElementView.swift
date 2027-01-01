#if os(tvOS)
import HAKit
import SwiftUI

/// One element over the picture of a `picture-elements` card: an entity's icon or state, a button, an
/// icon, another picture. Selecting it does what a tile's does, and holding Select opens the details.
struct TVPictureElementView: View {
    @EnvironmentObject private var context: DashboardContext
    @Environment(\.dashboardTheme) private var theme
    @ObservedObject private var entity: DashboardEntityObservable
    @ObservedObject private var imageEntity: DashboardEntityObservable
    @State private var picture: UIImage?

    private let element: HADashboardElement

    init(element: HADashboardElement, entity: DashboardEntityObservable, imageEntity: DashboardEntityObservable) {
        self.element = element
        self.entity = entity
        self.imageEntity = imageEntity
    }

    var body: some View {
        switch element.kind {
        case .stateIcon, .stateBadge, .icon:
            control { isFocused in
                TVPictureIcon(icon: icon, color: iconColor, isFocused: isFocused)
            }
        case .stateLabel:
            control { pill(label, isFocused: $0) }
        case .serviceButton:
            control { pill(element.title ?? "", isFocused: $0) }
        case .image:
            control { isFocused in
                image
                    .overlay {
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(.white.opacity(isFocused ? 1 : 0), lineWidth: TVDashboardMetrics.borderWidth)
                    }
            }
            .serverPicture(imageSource, into: $picture)
        case .conditional, .unknown:
            // The card has put a conditional element's elements in its place; a custom one is not drawn.
            EmptyView()
        }
    }

    /// The element as a stop for the remote, or only drawn when there is nothing it could do.
    @ViewBuilder
    private func control(@ViewBuilder _ label: @escaping (_ isFocused: Bool) -> some View) -> some View {
        if let action {
            TVPictureControl(
                caption: caption,
                accessibilityLabel: caption ?? element.title ?? element.icon ?? "",
                hold: element.entity.map { entityId in
                    (context.strings.details, { context.run(.moreInfo(entityId: entityId)) })
                },
                action: action,
                label: label
            )
        } else {
            label(false)
        }
    }

    private var action: (() -> Void)? {
        if element.kind == .serviceButton {
            return element.call.map { call in { context.perform(.performAction(call)) } }
        }
        if let entityId = element.entity {
            let tile = TVEntityTile(entity: entityId, tapAction: element.tapAction)
            return { context.run(tile.selectAction(domain: tile.domain), entityId: entityId) }
        }
        return element.tapAction.flatMap { action in
            action.isActionable ? { context.run(action) } : nil
        }
    }

    /// What the bubble says: whose it is and what it is doing. A button's own words are on it.
    private var caption: String? {
        guard let entityId = element.entity else {
            return element.kind == .serviceButton ? nil : element.title
        }
        let presenter = context.presenter
        let name = element.name ?? element.title ?? presenter.name(entityId: entityId, entity: entity.entity)
        guard element.kind != .stateLabel, let state = entity.entity else {
            return name
        }
        return "\(name) · \(presenter.stateText(state))"
    }

    private var icon: MaterialDesignIcons {
        guard let entityId = element.entity else {
            return MaterialDesignIcons(serversideValueNamed: element.icon ?? "", fallback: .helpCircleOutlineIcon)
        }
        return context.presenter.icon(entityId: entityId, entity: entity.entity, override: element.icon)
    }

    private var iconColor: Color {
        if let color = theme.color(named: PictureElementStyle(element.style).color) {
            return color
        }
        guard element.entity != nil, element.usesStateColor != false else {
            return .white
        }
        return theme.color(context.presenter.themedColor(entity: entity.entity, override: nil))
    }

    private var label: String {
        let presenter = context.presenter
        let value = entity.entity.map { entity in
            element.attribute.map { presenter.attributeText($0, of: entity) } ?? presenter.stateText(entity)
        }
        return "\(element.prefix ?? "")\(value ?? "")\(element.suffix ?? "")"
    }

    private func pill(_ text: String, isFocused: Bool) -> some View {
        Text(text)
            .font(.system(size: 25, weight: .medium))
            .foregroundStyle(
                isFocused ? .black : theme
                    .color(named: PictureElementStyle(element.style).color) ?? .white
            )
            .lineLimit(1)
            .padding(.horizontal, 22)
            .frame(height: 50)
            .background(isFocused ? .white : .black.opacity(0.7), in: Capsule())
            .fixedSize()
    }

    @ViewBuilder private var image: some View {
        if let picture {
            Image(uiImage: picture)
                .resizable()
                .scaledToFit()
        } else {
            Color.clear
                .frame(width: 1, height: 1)
        }
    }

    private var imageSource: DashboardImageSource? {
        PictureElementsImage.source(
            cameraImage: element.cameraImage,
            stateImage: element.stateImage,
            entity: entity.entity,
            imageEntityId: element.imageEntity,
            imageEntity: imageEntity.entity,
            image: (theme.isDark ? element.darkModeImage : nil) ?? element.image?.source
        )
    }
}
#endif
