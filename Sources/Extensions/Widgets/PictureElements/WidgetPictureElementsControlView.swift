import AppIntents
import Shared
import SwiftUI
import WidgetKit

/// One icon on the picture, with the room around it that takes its taps. With a number, the button
/// of that number beside the picture instead.
@available(iOS 17, *)
struct WidgetPictureElementsControlView: View {
    let control: WidgetPictureElementsControl
    let state: WidgetEntityState?
    let serverId: String
    let center: CGPoint
    let tapArea: CGRect
    /// The number of the button. `nil` for an icon on the picture.
    var number: Int?
    /// Whether the button is on something light, and so has to be dark itself.
    var isOnLightBackground = false

    /// How far a tile stays from the edges of its tap area, which is half of what is between two tiles.
    private static let tileInset: CGFloat = 3

    /// Dimmed, so that what is on stands out.
    private static let offColor = Color.white.opacity(0.55)

    private var domain: Domain? {
        Domain(entityId: control.entityId)
    }

    /// On, open, or whatever else the domain counts as not at rest.
    private var isActive: Bool {
        state.map { EntityStateActive.isActive(domain: domain, state: $0.rawState) } ?? false
    }

    var body: some View {
        Group {
            if control.togglesInPlace {
                if let optimistic = WidgetOptimisticToggle(domain: domain, state: state) {
                    Toggle(isOn: optimistic.isOn, intent: toggleIntent(targetValue: !optimistic.isOn)) {
                        EmptyView()
                    }
                    .toggleStyle(WidgetPictureElementsToggleStyle(initialIsOn: optimistic.isOn) { isOn in
                        label(color: isOn ? optimistic.onColor : Self.offColor, isActive: isOn)
                    })
                } else {
                    // Not a plain on or off, so the intent looks at the state to decide which way to go.
                    Button(intent: toggleIntent(targetValue: nil)) {
                        label(color: state?.iconColor(domain: domain) ?? Self.offColor, isActive: isActive)
                    }
                    .buttonStyle(.plain)
                }
            } else if let url = AppConstants.openEntityDeeplinkURL(entityId: control.entityId, serverId: serverId) {
                Link(destination: url) {
                    label(color: state?.iconColor(domain: domain) ?? Self.offColor, isActive: isActive)
                }
            }
        }
        .accessibilityLabel(Text(verbatim: control.name ?? control.entityId))
        .accessibilityValue(Text(verbatim: state?.value ?? ""))
        .position(x: tapArea.midX, y: tapArea.midY)
    }

    /// The icon where the card has it, in a frame that takes the taps of the whole area around it.
    /// The frame is the area: WidgetKit goes by the frame of a control, not by its shape.
    @ViewBuilder
    private func label(color: Color, isActive: Bool) -> some View {
        let fallback = domain?.icon(deviceClass: state?.deviceClass, state: state?.domainState) ?? .gridIcon
        let icon = control.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: fallback) } ?? fallback
        if let number {
            button(number: number, icon: icon, color: color, isActive: isActive)
        } else {
            WidgetPictureElementsIconView(icon: icon, color: color)
                .position(x: center.x - tapArea.minX, y: center.y - tapArea.minY)
                .frame(width: tapArea.width, height: tapArea.height)
                .contentShape(Rectangle())
        }
    }

    /// The number as it is on the picture, and the icon, on a tile that is tinted with the color of
    /// the state while the entity is active. No outlines: a widget full of them reads as a grid of
    /// boxes rather than as buttons.
    private func button(number: Int, icon: MaterialDesignIcons, color: Color, isActive: Bool) -> some View {
        let ink: Color = isOnLightBackground ? .black : .white
        let size = CGSize(
            width: max(tapArea.width - 2 * Self.tileInset, 0),
            height: max(tapArea.height - 2 * Self.tileInset, 0)
        )
        return Group {
            // Side by side where the tile is wide enough for both with room to spare, or too low
            // for one above the other.
            if size.width >= 50 || size.height < 42 {
                HStack(spacing: 5) {
                    tileContent(number: number, icon: icon, color: color, isActive: isActive, ink: ink)
                }
            } else {
                VStack(spacing: 2) {
                    tileContent(number: number, icon: icon, color: color, isActive: isActive, ink: ink)
                }
            }
        }
        .frame(width: size.width, height: size.height)
        .background(
            isActive ? color.opacity(0.24) : ink.opacity(0.09),
            in: RoundedRectangle(cornerRadius: 12, style: .continuous)
        )
        .frame(width: tapArea.width, height: tapArea.height)
        .contentShape(Rectangle())
    }

    @ViewBuilder
    private func tileContent(
        number: Int,
        icon: MaterialDesignIcons,
        color: Color,
        isActive: Bool,
        ink: Color
    ) -> some View {
        WidgetPictureElementsNumberView(number: number, activeColor: isActive ? color : nil)
        MaterialDesignIconsImage(icon: icon, size: 18)
            .foregroundStyle(isActive ? color : ink.opacity(0.5))
    }

    private func toggleIntent(targetValue: Bool?) -> CustomWidgetToggleAppIntent {
        let intent = CustomWidgetToggleAppIntent()
        intent.serverId = serverId
        intent.domain = domain?.rawValue
        intent.entityId = control.entityId
        intent.widgetShowingStates = true
        intent.targetValue = targetValue
        return intent
    }
}

@available(iOS 17, *)
#Preview {
    WidgetPictureElementsControlView(
        control: WidgetPictureElementsSample.layout.controls[0],
        state: nil,
        serverId: "server",
        center: CGPoint(x: 50, y: 50),
        tapArea: CGRect(x: 20, y: 20, width: 60, height: 60)
    )
    .frame(width: 100, height: 100)
}
