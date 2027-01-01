import Shared
import SwiftUI
import WidgetKit

@available(iOS 17, *)
struct WidgetPictureElementsView: View {
    @Environment(\.widgetRenderingMode) private var renderingMode

    let entry: WidgetPictureElementsEntry

    /// Where a tap on the picture itself goes: the dashboard the card is on.
    private var pageURL: URL? {
        entry.card.flatMap { AppConstants.openPageDeeplinkURL(path: $0.dashboardPath, serverId: $0.serverId) }
    }

    var body: some View {
        if let picture = entry.picture, let entryGeometry = entry.geometry {
            // Laid out in the size the widget really has: it is not always the one the timeline was made for.
            GeometryReader { proxy in
                let centered = entryGeometry.resized(to: proxy.size)
                let buttons = entry.showNumberedButtons ? centered.numberedButtons(
                    count: entry.controls.count,
                    hasReloadControl: entry.showLastUpdateTime
                ) : nil
                ZStack(alignment: .topLeading) {
                    if let buttons {
                        numbered(picture, buttons)
                    } else {
                        controlsOnThePicture(picture, centered)
                    }
                }
                // Everything is placed by its distance from the left of the picture, which a
                // right-to-left language does not mirror.
                .environment(\.layoutDirection, .leftToRight)
                .widgetReloadable(
                    entry.showLastUpdateTime,
                    intent: WidgetRefreshAppIntent(kind: .pictureElements),
                    elsewhere: pageURL ?? AppConstants.deeplinkURL
                )
            }
            .widgetBackground(entry.background.color)
            .widgetURL(pageURL)
        } else {
            WidgetEmptyStateView(message: message)
                .widgetBackground(Color.widgetPrimaryBackground)
        }
    }

    /// Each icon where the card has it, taking the taps around it.
    @ViewBuilder
    private func controlsOnThePicture(_ picture: UIImage, _ centered: WidgetPictureElementsGeometry) -> some View {
        let positions = entry.controls.map(\.position)
        let reloadCorner = entry.showLastUpdateTime ? centered.emptiestCorner(for: positions) : nil
        // The picture makes room for the time, as far as the widget has any.
        let geometry = reloadCorner.map { centered.makingRoom(in: $0) } ?? centered
        let points = positions.map { geometry.point(for: $0) }
        let reloadFrame = reloadCorner.map { geometry.reloadControlFrame(in: $0) }
        let tapAreas = geometry.tapAreas(for: points, avoiding: reloadFrame)
        self.picture(picture, geometry)
        // Under the icons: one that is in every corner's way still takes its own taps.
        if let reloadCorner, let reloadFrame {
            WidgetPictureElementsReloadControl(date: entry.statesDate, frame: reloadFrame, corner: reloadCorner)
        }
        ForEach(Array(entry.controls.enumerated()), id: \.element.id) { index, control in
            WidgetPictureElementsControlView(
                control: control,
                state: entry.states[control.entityId],
                serverId: entry.card?.serverId ?? "",
                center: points[index],
                tapArea: tapAreas[index]
            )
        }
    }

    /// A number where the card has each icon, and beside the picture a button for each number:
    /// icons that are too close together to tap are easy to tell apart and to tap this way.
    @ViewBuilder
    private func numbered(_ picture: UIImage, _ buttons: WidgetPictureElementsNumberedButtons) -> some View {
        let geometry = buttons.geometry
        let order = WidgetPictureElementsGeometry.readingOrder(of: entry.controls.map(\.position))
        let isOnLight = WidgetPictureElementsEdgeColors.isLight(
            colorBehindButtons(beside: geometry),
            over: UIColor(entry.background.color)
        )
        self.picture(picture, geometry)
        ForEach(Array(order.enumerated()), id: \.element) { place, index in
            let control = entry.controls[index]
            let state = entry.states[control.entityId]
            let point = geometry.point(for: control.position)
            let domain = Domain(entityId: control.entityId)
            let isActive = state.map { EntityStateActive.isActive(domain: domain, state: $0.rawState) } ?? false
            WidgetPictureElementsNumberView(
                number: place + 1,
                activeColor: isActive ? state?.iconColor(domain: domain) : nil
            )
            .position(x: point.x, y: point.y)
            // The button says what it is.
            .accessibilityHidden(true)
            WidgetPictureElementsControlView(
                control: control,
                state: state,
                serverId: entry.card?.serverId ?? "",
                center: point,
                tapArea: buttons.frames[place],
                number: place + 1,
                isOnLightBackground: isOnLight
            )
        }
        if entry.showLastUpdateTime {
            WidgetPictureElementsReloadControl(
                date: entry.statesDate,
                frame: geometry.reloadControlFrame(in: .bottomRight),
                corner: .bottomRight
            )
        }
    }

    /// What the numbered buttons are on: the color of the edge of the picture they are next to,
    /// where the edges are drawn.
    private func colorBehindButtons(beside geometry: WidgetPictureElementsGeometry) -> UIColor {
        guard entry.background == .picture, renderingMode == .fullColor, let colors = entry.edgeColors else {
            return UIColor(entry.background.color)
        }
        return geometry.pictureSize.height < geometry.size.height ? colors.bottom : colors.right
    }

    /// The picture, and around it the colors of its edges.
    @ViewBuilder
    private func picture(_ picture: UIImage, _ geometry: WidgetPictureElementsGeometry) -> some View {
        // A tinted Home Screen would make plain blocks of these.
        if entry.background == .picture, renderingMode == .fullColor, let colors = entry.edgeColors {
            edges(colors, around: geometry.pictureFrame, in: geometry.size)
        }
        Group {
            if #available(iOS 18, *) {
                // Which rooms are lit is all in the colors, so a tinted Home Screen must
                // not take them away.
                Image(uiImage: picture).resizable().widgetAccentedRenderingMode(.fullColor)
            } else {
                Image(uiImage: picture).resizable()
            }
        }
        .frame(width: geometry.pictureSize.width, height: geometry.pictureSize.height)
        .position(x: geometry.pictureFrame.midX, y: geometry.pictureFrame.midY)
        .accessibilityHidden(true)
    }

    /// The room the picture leaves, in the colors of the edges it is next to. The picture fills
    /// the widget one way, so the room is above and below it, or left and right of it.
    @ViewBuilder
    private func edges(
        _ colors: WidgetPictureElementsEdgeColors,
        around frame: CGRect,
        in size: CGSize
    ) -> some View {
        // Each goes a little under the picture, so that no line of the background is left between them.
        let overlap: CGFloat = 1
        if frame.height < size.height {
            edge(colors.top, CGRect(x: 0, y: 0, width: size.width, height: frame.minY + overlap))
            edge(colors.bottom, CGRect(
                x: 0, y: frame.maxY - overlap, width: size.width, height: size.height - frame.maxY + overlap
            ))
        } else {
            edge(colors.left, CGRect(x: 0, y: 0, width: frame.minX + overlap, height: size.height))
            edge(colors.right, CGRect(
                x: frame.maxX - overlap, y: 0, width: size.width - frame.maxX + overlap, height: size.height
            ))
        }
    }

    private func edge(_ color: UIColor, _ frame: CGRect) -> some View {
        Color(uiColor: color)
            .frame(width: max(frame.width, 0), height: max(frame.height, 0))
            .position(x: frame.midX, y: frame.midY)
            .accessibilityHidden(true)
    }

    private var message: String {
        if entry.card == nil {
            L10n.Widgets.PictureElements.notConfigured
        } else if entry.isCardGone {
            L10n.Widgets.PictureElements.cardGone
        } else {
            L10n.Widgets.PictureElements.unavailable
        }
    }
}

@available(iOS 17, *)
#Preview {
    WidgetPictureElementsView(entry: WidgetPictureElementsSample.entry(size: CGSize(width: 364, height: 170)))
        .frame(width: 364, height: 170)
}

@available(iOS 17, *)
#Preview("Last update time") {
    WidgetPictureElementsView(entry: {
        var entry = WidgetPictureElementsSample.entry(size: CGSize(width: 364, height: 170))
        entry.statesDate = Date()
        entry.showLastUpdateTime = true
        return entry
    }())
        .frame(width: 364, height: 170)
}
