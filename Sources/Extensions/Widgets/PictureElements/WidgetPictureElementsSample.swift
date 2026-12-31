import CoreGraphics
import Shared
import UIKit

/// A made-up flat with three rooms, for the widget gallery and previews.
enum WidgetPictureElementsSample {
    static let layout = WidgetPictureElementsLayout(
        imagePath: "sample",
        layers: [],
        controls: rooms.map { room in
            .init(
                id: room.entityId,
                entityId: room.entityId,
                name: nil,
                icon: nil,
                position: CGPoint(x: room.frame.midX, y: room.frame.midY),
                action: .toggle
            )
        }
    )

    static func entry(size: CGSize) -> WidgetPictureElementsEntry {
        let geometry = WidgetPictureElementsGeometry(size: size, aspectRatio: 2)
        let picture = UIGraphicsImageRenderer(size: geometry.pictureSize).image { context in
            UIColor(white: 0.12, alpha: 1).setFill()
            context.fill(CGRect(origin: .zero, size: geometry.pictureSize))
            for room in rooms {
                let first = geometry.point(for: room.frame.origin)
                let last = geometry.point(for: CGPoint(x: room.frame.maxX, y: room.frame.maxY))
                let frame = CGRect(
                    x: min(first.x, last.x) - geometry.pictureFrame.minX,
                    y: min(first.y, last.y) - geometry.pictureFrame.minY,
                    width: abs(first.x - last.x),
                    height: abs(first.y - last.y)
                )
                (room.isOn ? UIColor(red: 0.98, green: 0.8, blue: 0.5, alpha: 1) : UIColor(white: 0.25, alpha: 1))
                    .setFill()
                context.fill(frame.insetBy(dx: 2, dy: 2))
            }
        }
        return .init(
            picture: picture,
            edgeColors: WidgetPictureElementsRenderer.edgeColors(of: picture),
            geometry: geometry,
            controls: layout.controls,
            states: Dictionary(uniqueKeysWithValues: rooms.map { room in
                let state: Domain.State = room.isOn ? .on : .off
                return (room.entityId, WidgetEntityState(
                    value: state.rawValue,
                    domainState: state,
                    rawState: state.rawValue,
                    deviceClass: nil,
                    liveColorHex: nil,
                    groupMemberDomain: nil
                ))
            })
        )
    }

    private static let rooms: [(entityId: String, frame: CGRect, isOn: Bool)] = [
        ("light.living_room", CGRect(x: 0.03, y: 0.05, width: 0.5, height: 0.9), true),
        ("light.kitchen", CGRect(x: 0.55, y: 0.05, width: 0.42, height: 0.42), false),
        ("light.bedroom", CGRect(x: 0.55, y: 0.5, width: 0.42, height: 0.45), false),
    ]
}
