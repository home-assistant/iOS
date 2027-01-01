import HAKit
import SwiftUI

/// One element over the picture of a `picture-elements` card, drawn as the frontend's
/// `hui-*-element` of its type draws it: an entity's badge, its icon in its state's colour, its
/// state as text, a button that performs an action, an icon, a picture. A tap does what the element
/// is set to, or opens its entity's details.
struct DashboardPictureElementView: View {
    @EnvironmentObject private var context: DashboardContext
    @ObservedObject private var states: DashboardStateStore
    let element: HADashboardElement
    @State private var image: UIImage?

    init(element: HADashboardElement, states: DashboardStateStore) {
        self.element = element
        self.states = states
    }

    var body: some View {
        let style = PictureElementStyle(element.style)
        let color = Self.color(css: style.color)
        content(style: style)
            .haTextStyle(.primary, unless: color)
            .contentShape(Rectangle())
            .onTapGesture {
                tap()
            }
    }

    @ViewBuilder
    private func content(style: PictureElementStyle) -> some View {
        let presenter = context.presenter
        let entityId = element.entity ?? ""
        let entity = states.entity(entityId)
        switch element.kind {
        case .stateBadge:
            let number = entity.flatMap { Double($0.state) }
            let unit = entity?.attributes.dictionary["unit_of_measurement"] as? String
            HALabelBadge(
                label: number == nil ? entity.map(presenter.stateText) : unit,
                description: element.name ?? presenter.name(entityId: entityId, entity: entity),
                value: number.map(presenter.format),
                icon: number == nil ? presenter.icon(entityId: entityId, entity: entity, override: element.icon) : nil,
                color: presenter.color(entity: entity)
            )
        case .stateIcon:
            // `state-badge`: the icon, 24 in a 40 circle, in its state's colour unless told not to.
            MaterialDesignIconsImage(
                icon: presenter.icon(entityId: entityId, entity: entity, override: element.icon),
                size: style.iconSize ?? 24
            )
            .haTextStyle(
                .primary,
                unless: element.usesStateColor == false ? nil : presenter.color(entity: entity)
            )
            .frame(width: 40, height: 40)
        case .stateLabel:
            let value = entity.map { entity in
                element.attribute.map { presenter.attributeText($0, of: entity) } ?? presenter.stateText(entity)
            }
            Text("\(element.prefix ?? "")\(value ?? "")\(element.suffix ?? "")")
                .lineLimit(1)
                .fixedSize()
                .padding(DesignSystem.Spaces.one)
        case .serviceButton:
            Text(element.title ?? "")
                .haFont(.system(size: 14, weight: .medium))
                .foregroundStyle(Color.haPrimary)
                .padding(.horizontal, DesignSystem.Spaces.oneAndHalf)
                .frame(height: 32)
                .accessibilityAddTraits(.isButton)
        case .icon:
            MaterialDesignIconsImage(
                icon: MaterialDesignIcons(serversideValueNamed: element.icon ?? "", fallback: .helpCircleOutlineIcon),
                size: style.iconSize ?? 24
            )
            .frame(width: style.iconSize ?? 24, height: style.iconSize ?? 24)
        case .image:
            let source = PictureElementsImage.source(
                cameraImage: element.cameraImage,
                stateImage: element.stateImage,
                entity: entity,
                imageEntityId: element.imageEntity,
                imageEntity: element.imageEntity.flatMap(states.entity),
                image: element.image?.source
            )
            Group {
                if let image {
                    Image(uiImage: image)
                        .resizable()
                        .scaledToFit()
                } else {
                    Color.clear.frame(width: 1, height: 1)
                }
            }
            .task(id: source) {
                image = nil
                if let source {
                    image = await context.loadImage(source)
                }
            }
        case .conditional, .unknown:
            // A conditional element's elements are placed by the card; a custom one is not drawn.
            EmptyView()
        }
    }

    /// What a tap does: the element's `tap_action`, or what its type does by default, its entity's
    /// details, or the action a service button performs.
    private func tap() {
        switch element.kind {
        case .serviceButton:
            if let call = element.call {
                context.perform(.performAction(call))
            }
        case .stateBadge, .stateIcon, .stateLabel, .icon, .image:
            context.run(
                element.tapAction,
                entityId: element.entity,
                fallback: element.entity == nil ? .none : .moreInfo(entityId: nil),
                doubleTap: element.doubleTapAction
            )
        case .conditional, .unknown:
            break
        }
    }

    /// A CSS colour of an element's style: a theme variable, a theme colour's name or a hex.
    static func color(css: String?) -> Color? {
        guard let css = css?.trimmingCharacters(in: .whitespaces) else {
            return nil
        }
        if css.hasPrefix("var("), let end = css.firstIndex(of: ")") {
            guard let variable = css[css.index(css.startIndex, offsetBy: 4) ..< end].split(separator: ",").first?
                .trimmingCharacters(in: .whitespaces) else {
                return nil
            }
            // A theme colour's variable (`--primary-color`, `--red-color`) reads as the colour's name,
            // which follows the theme; any other variable as itself.
            if variable.hasPrefix("--"), variable.hasSuffix("-color"),
               let named = DashboardColor.color(named: String(variable.dropFirst(2).dropLast(6))) {
                return named
            }
            return FrontendColors(rawValue: variable)?.color
        }
        return DashboardColor.color(named: css)
    }
}

#Preview {
    if case let .pictureElements(card) = DashboardPreviewFixtures.card(yaml: """
    type: picture-elements
    image: /local/floorplan.png
    elements:
      - type: state-badge
        entity: sensor.living_room_temperature
    """).content, let element = card.elements.first {
        DashboardPictureElementView(element: element, states: DashboardPreviewFixtures.context.states)
            .padding()
            .environmentObject(DashboardPreviewFixtures.context)
    }
}
