import AppIntents
import Shared
import SwiftUI
import WidgetKit

/// One icon on the picture, with the room around it that takes its taps.
@available(iOS 17, *)
struct WidgetPictureElementsControlView: View {
    let control: WidgetPictureElementsControl
    let state: WidgetEntityState?
    let serverId: String
    let center: CGPoint
    let tapArea: CGRect

    /// Dimmed, so that what is on stands out.
    private static let offColor = Color.white.opacity(0.55)

    private var domain: Domain? {
        Domain(entityId: control.entityId)
    }

    var body: some View {
        Group {
            if control.togglesInPlace {
                if let optimistic = WidgetOptimisticToggle(domain: domain, state: state) {
                    Toggle(isOn: optimistic.isOn, intent: toggleIntent(targetValue: !optimistic.isOn)) {
                        EmptyView()
                    }
                    .toggleStyle(WidgetPictureElementsToggleStyle(initialIsOn: optimistic.isOn) { isOn in
                        label(color: isOn ? optimistic.onColor : Self.offColor)
                    })
                } else {
                    // Not a plain on or off, so the intent looks at the state to decide which way to go.
                    Button(intent: toggleIntent(targetValue: nil)) {
                        label(color: state?.iconColor(domain: domain) ?? Self.offColor)
                    }
                    .buttonStyle(.plain)
                }
            } else if let url = AppConstants.openEntityDeeplinkURL(entityId: control.entityId, serverId: serverId) {
                Link(destination: url) {
                    label(color: state?.iconColor(domain: domain) ?? Self.offColor)
                }
            }
        }
        .accessibilityLabel(Text(verbatim: control.name ?? control.entityId))
        .accessibilityValue(Text(verbatim: state?.value ?? ""))
        .position(x: tapArea.midX, y: tapArea.midY)
    }

    /// The icon where the card has it, in a frame that takes the taps of the whole area around it.
    /// The frame is the area: WidgetKit goes by the frame of a control, not by its shape.
    private func label(color: Color) -> some View {
        let fallback = domain?.icon(state: state?.domainState) ?? .gridIcon
        return WidgetPictureElementsIconView(
            icon: control.icon.map { MaterialDesignIcons(serversideValueNamed: $0, fallback: fallback) } ?? fallback,
            color: color
        )
        .position(x: center.x - tapArea.minX, y: center.y - tapArea.minY)
        .frame(width: tapArea.width, height: tapArea.height)
        .contentShape(Rectangle())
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
