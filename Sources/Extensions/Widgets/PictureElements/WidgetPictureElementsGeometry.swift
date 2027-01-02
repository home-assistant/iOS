import CoreGraphics
import Foundation

/// Where the picture and its controls go in a widget of a given size.
struct WidgetPictureElementsGeometry: Equatable {
    /// Half the width a control's tap area grows to when nothing is next to it.
    static let maximumTapRadius: CGFloat = 32
    /// The room the reload control takes in its corner: its label, and enough around it for a finger.
    static let reloadControlSize = CGSize(width: 100, height: 34)
    /// The smallest a numbered button may be for a finger, and the highest it is made.
    static let minimumButtonSide: CGFloat = 40
    static let maximumButtonHeight: CGFloat = 60
    /// Kept free around the numbered buttons: between them and the picture, and along the edges of
    /// the widget.
    static let buttonsMargin: CGFloat = 6
    /// How far apart in height, in fractions of the picture, icons still read as one row.
    static let numberingRowHeight: CGFloat = 0.15

    let size: CGSize
    /// The size of the picture as it is shown: as large as fits the widget without cropping it.
    let pictureSize: CGSize
    /// Where the picture is: in the middle, unless it made room for the reload control.
    let pictureFrame: CGRect

    init(size: CGSize, aspectRatio: CGFloat) {
        // The side that fills the widget is the widget's own: worked back from the other it can come
        // out a hair short, and the picture would seem to leave room there.
        let pictureSize = size.height * aspectRatio < size.width
            ? CGSize(width: size.height * aspectRatio, height: size.height)
            : CGSize(width: size.width, height: size.width / aspectRatio)
        self.init(size: size, pictureSize: pictureSize, pictureOrigin: CGPoint(
            x: (size.width - pictureSize.width) / 2,
            y: (size.height - pictureSize.height) / 2
        ))
    }

    private init(size: CGSize, pictureSize: CGSize, pictureOrigin: CGPoint) {
        self.size = size
        self.pictureSize = pictureSize
        self.pictureFrame = CGRect(origin: pictureOrigin, size: pictureSize)
    }

    /// The same picture in the middle of a widget of another size.
    func resized(to size: CGSize) -> WidgetPictureElementsGeometry {
        .init(size: size, aspectRatio: pictureSize.width / pictureSize.height)
    }

    /// The same picture, moved away from `corner` so that the reload control there covers as little
    /// of it as the widget has room for. A picture that leaves the control enough room stays in the
    /// middle.
    func makingRoom(in corner: WidgetPictureElementsCorner) -> WidgetPictureElementsGeometry {
        let control = reloadControlFrame(in: corner).size
        func origin(spare: CGFloat, needed: CGFloat, isAtEnd: Bool) -> CGFloat {
            // The room on the side of the control: half of what is spare, or else what the control
            // needs, or else all there is.
            let room = max(spare / 2, min(spare, needed))
            return isAtEnd ? spare - room : room
        }
        return .init(size: size, pictureSize: pictureSize, pictureOrigin: CGPoint(
            x: origin(spare: size.width - pictureSize.width, needed: control.width, isAtEnd: corner.isRight),
            y: origin(spare: size.height - pictureSize.height, needed: control.height, isAtEnd: corner.isBottom)
        ))
    }

    /// The point of the widget that shows `position`, given in fractions of the picture.
    func point(for position: CGPoint) -> CGPoint {
        CGPoint(
            x: pictureFrame.minX + position.x * pictureSize.width,
            y: pictureFrame.minY + position.y * pictureSize.height
        )
    }

    /// The tap area of each point: the room around it up to `maximumTapRadius`, ending halfway to
    /// each other point. Icons on a floor plan are often closer than a finger is wide, so each gets
    /// what room there is.
    ///
    /// WidgetKit gives a tap to a control by its frame, and where two frames overlap to the one on
    /// top, whatever shape the controls have. So the areas are rectangles and no two share any room:
    /// two points stop at the line halfway between them, across the direction they are farther apart
    /// in. None reaches into `reserved` either, where the widget has a control of its own.
    func tapAreas(for points: [CGPoint], avoiding reserved: CGRect? = nil) -> [CGRect] {
        let radius = Self.maximumTapRadius
        return points.enumerated().map { index, point in
            var (minX, maxX) = (max(point.x - radius, 0), min(point.x + radius, size.width))
            var (minY, maxY) = (max(point.y - radius, 0), min(point.y + radius, size.height))
            for (otherIndex, other) in points.enumerated() where otherIndex != index && other != point {
                let (halfX, halfY) = ((point.x + other.x) / 2, (point.y + other.y) / 2)
                if abs(other.x - point.x) >= abs(other.y - point.y) {
                    if other.x > point.x { maxX = min(maxX, halfX) } else { minX = max(minX, halfX) }
                } else {
                    if other.y > point.y { maxY = min(maxY, halfY) } else { minY = max(minY, halfY) }
                }
            }
            let area = CGRect(x: minX, y: minY, width: max(maxX - minX, 0), height: max(maxY - minY, 0))
            return reserved.map { Self.cut(area, of: point, outOf: $0) } ?? area
        }
    }

    // MARK: Reload control

    /// Where the reload control goes when it is in `corner`.
    func reloadControlFrame(in corner: WidgetPictureElementsCorner) -> CGRect {
        let width = min(Self.reloadControlSize.width, size.width)
        let height = min(Self.reloadControlSize.height, size.height)
        return CGRect(
            x: corner.isRight ? size.width - width : 0,
            y: corner.isBottom ? size.height - height : 0,
            width: width,
            height: height
        )
    }

    /// The corner whose nearest icon is the farthest away, so that the reload control covers no icon
    /// and is not tapped for one. `positions` are in fractions of the picture: where the icons are
    /// in the widget depends on the corner, which the picture makes room in.
    func emptiestCorner(for positions: [CGPoint]) -> WidgetPictureElementsCorner {
        func room(_ corner: WidgetPictureElementsCorner) -> CGFloat {
            let moved = makingRoom(in: corner)
            let frame = moved.reloadControlFrame(in: corner)
            return positions.map { position in
                let point = moved.point(for: position)
                return hypot(
                    max(frame.minX - point.x, 0, point.x - frame.maxX),
                    max(frame.minY - point.y, 0, point.y - frame.maxY)
                )
            }.min() ?? .infinity
        }
        // The first of those with the most room: `max` only replaces what it has with more.
        return WidgetPictureElementsCorner.allCases.max { room($0) < room($1) } ?? .bottomRight
    }

    // MARK: Numbered buttons

    /// The picture against the top or the left of the widget, and a button for each of `count`
    /// icons in the room that leaves, as large as they all fit. The reload control is under them,
    /// in the bottom right. `nil` when the room is not enough for buttons a finger can tap.
    func numberedButtons(count: Int, hasReloadControl: Bool) -> WidgetPictureElementsNumberedButtons? {
        guard count > 0 else { return nil }
        var room = pictureSize.height < size.height
            ? CGRect(x: 0, y: pictureSize.height, width: size.width, height: size.height - pictureSize.height)
            : CGRect(x: pictureSize.width, y: 0, width: size.width - pictureSize.width, height: size.height)
        room = room.insetBy(dx: Self.buttonsMargin, dy: Self.buttonsMargin)
        if hasReloadControl {
            // The reload control is in the margin as well.
            room.size.height -= Self.reloadControlSize.height - Self.buttonsMargin
        }
        guard room.width > 0, room.height > 0 else { return nil }
        var best: (columns: Int, size: CGSize)?
        // From the most columns down, so that of two ways that are as good the flatter one is taken.
        for columns in stride(from: count, through: 1, by: -1) {
            let rows = (count + columns - 1) / columns
            let button = CGSize(
                width: room.width / CGFloat(columns),
                height: min(room.height / CGFloat(rows), Self.maximumButtonHeight)
            )
            let side = min(button.width, button.height)
            let bestSide = best.map { min($0.size.width, $0.size.height) } ?? 0
            if side >= Self.minimumButtonSide, side > bestSide {
                best = (columns, button)
            }
        }
        guard let best else { return nil }
        return .init(
            geometry: .init(size: size, pictureSize: pictureSize, pictureOrigin: .zero),
            frames: (0 ..< count).map { index in
                CGRect(
                    x: room.minX + CGFloat(index % best.columns) * best.size.width,
                    y: room.minY + CGFloat(index / best.columns) * best.size.height,
                    width: best.size.width,
                    height: best.size.height
                )
            }
        )
    }

    /// The order the icons are numbered in: row by row from the top, each row from the left, the
    /// way the picture is read. Icons about as high as the first of a row are in that row.
    static func readingOrder(of positions: [CGPoint]) -> [Int] {
        let fromTheTop = positions.indices.sorted { (positions[$0].y, $0) < (positions[$1].y, $1) }
        var rows: [[Int]] = []
        for index in fromTheTop {
            if let first = rows.last?.first, positions[index].y - positions[first].y < numberingRowHeight {
                rows[rows.count - 1].append(index)
            } else {
                rows.append([index])
            }
        }
        return rows.flatMap { row in row.sorted { (positions[$0].x, $0) < (positions[$1].x, $1) } }
    }

    // MARK: Tap areas

    /// Cuts a tap area back to a straight line along `reserved`, on the side its point is on. Of the
    /// lines that do, the one that leaves it the most. A point inside `reserved` keeps its area: there
    /// is no side to cut it back to.
    private static func cut(_ area: CGRect, of point: CGPoint, outOf reserved: CGRect) -> CGRect {
        guard area.minX < reserved.maxX, area.maxX > reserved.minX,
              area.minY < reserved.maxY, area.maxY > reserved.minY else {
            return area
        }
        var cuts: [CGRect] = []
        if point.x <= reserved.minX {
            cuts.append(CGRect(x: area.minX, y: area.minY, width: reserved.minX - area.minX, height: area.height))
        } else if point.x >= reserved.maxX {
            cuts.append(CGRect(x: reserved.maxX, y: area.minY, width: area.maxX - reserved.maxX, height: area.height))
        }
        if point.y <= reserved.minY {
            cuts.append(CGRect(x: area.minX, y: area.minY, width: area.width, height: reserved.minY - area.minY))
        } else if point.y >= reserved.maxY {
            cuts.append(CGRect(x: area.minX, y: reserved.maxY, width: area.width, height: area.maxY - reserved.maxY))
        }
        return cuts.max { $0.width * $0.height < $1.width * $1.height } ?? area
    }
}
