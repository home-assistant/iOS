import CoreGraphics
@testable import HomeAssistant
import SwiftUI
import Testing

struct WidgetPictureElementsGeometryTests {
    /// Rows of controls, every other one shifted, with two pairs that almost touch.
    private static let positions: [CGPoint] = [
        (0.1, 0.2), (0.3, 0.2), (0.5, 0.2), (0.7, 0.2), (0.9, 0.2),
        (0.2, 0.5), (0.4, 0.5), (0.6, 0.5), (0.8, 0.5), (0.45, 0.6),
        (0.1, 0.8), (0.5, 0.8), (0.55, 0.85), (0.9, 0.8),
    ].map { CGPoint(x: $0.0, y: $0.1) }

    @Test func thePictureIsAsLargeAsFitsWithoutCroppingIt() {
        let medium = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 2)
        #expect(medium.pictureSize == CGSize(width: 340, height: 170))
        #expect(medium.point(for: .zero) == CGPoint(x: 12, y: 0))

        let tall = WidgetPictureElementsGeometry(size: .init(width: 342, height: 554), aspectRatio: 2)
        #expect(tall.pictureSize == CGSize(width: 342, height: 171))
        #expect(tall.point(for: CGPoint(x: 1, y: 1)) == CGPoint(x: 342, y: 362.5))
    }

    /// 640 by 951 is a shape whose height, worked back from its width, comes out a hair under 382.
    @Test func aPictureAsHighAsTheWidgetLeavesNoRoomUnderIt() throws {
        let large = WidgetPictureElementsGeometry(size: .init(width: 364, height: 382), aspectRatio: 640.0 / 951)
        #expect(large.pictureSize.height == 382)
        let buttons = try #require(large.numberedButtons(count: 4, hasReloadControl: true))
        #expect(buttons.frames.allSatisfy { $0.minX > large.pictureSize.width })
    }

    @Test func resizingKeepsTheShapeOfThePicture() {
        let medium = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 2)
        let resized = medium.resized(to: .init(width: 300, height: 100))
        #expect(resized.size == CGSize(width: 300, height: 100))
        #expect(resized.pictureSize == CGSize(width: 200, height: 100))
    }

    /// WidgetKit gives a tap to the control whose frame is on top, so no two frames may share any room.
    @Test(arguments: [CGSize(width: 338, height: 158), .init(width: 364, height: 170), .init(width: 342, height: 554)])
    func tapAreasNeverOverlap(size: CGSize) {
        let geometry = WidgetPictureElementsGeometry(size: size, aspectRatio: 2.3)
        let points = Self.positions.map { geometry.point(for: $0) }
        let areas = geometry.tapAreas(for: points)
        for (index, point) in points.enumerated() {
            #expect(areas[index].insetBy(dx: -0.01, dy: -0.01).contains(point))
            #expect(CGRect(origin: .zero, size: size).insetBy(dx: -0.01, dy: -0.01).contains(areas[index]))
            for other in areas.indices where other > index {
                let shared = areas[index].intersection(areas[other])
                #expect(shared.isNull || shared.width < 0.01 || shared.height < 0.01, "icons \(index) and \(other)")
            }
        }
    }

    @Test func aLoneControlGetsTheLargestArea() throws {
        let geometry = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 2)
        let side = 2 * WidgetPictureElementsGeometry.maximumTapRadius
        #expect(geometry.tapAreas(for: [CGPoint(x: 100, y: 85)]) == [CGRect(x: 68, y: 53, width: side, height: side)])
    }

    @Test func twoControlsStopHalfwayAcrossTheDirectionTheyAreFartherApartIn() {
        let geometry = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 2)
        // One is up and to the right of the other, more to the right than up: an icon on top of another.
        let areas = geometry.tapAreas(for: [CGPoint(x: 100, y: 85), CGPoint(x: 112, y: 76)])
        #expect(areas == [
            CGRect(x: 68, y: 53, width: 38, height: 64),
            CGRect(x: 106, y: 44, width: 38, height: 64),
        ])
        // One right below the other.
        let stacked = geometry.tapAreas(for: [CGPoint(x: 100, y: 60), CGPoint(x: 104, y: 80)])
        #expect(stacked == [
            CGRect(x: 68, y: 28, width: 64, height: 42),
            CGRect(x: 72, y: 70, width: 64, height: 42),
        ])
        // Two in the same place cannot be told apart: each keeps the whole area.
        let same = geometry.tapAreas(for: [CGPoint(x: 100, y: 85), CGPoint(x: 100, y: 85)])
        #expect(same[0] == same[1])
        #expect(same[0].width == 64)
    }

    // MARK: - Numbered buttons

    @Test func numberedButtonsFillTheRoomThePictureLeaves() throws {
        // A wide picture in a large widget: 242 pt are left under it. 6 pt of them stay free under
        // the picture, and 34 pt at the bottom are for the time.
        let large = WidgetPictureElementsGeometry(size: .init(width: 364, height: 382), aspectRatio: 2.6)
        let few = try #require(large.numberedButtons(count: 3, hasReloadControl: true))
        #expect(few.geometry.pictureFrame == CGRect(x: 0, y: 0, width: 364, height: 140))
        // One row, no higher than a button is made, and clear of the edges of the widget.
        #expect(few.frames.map(\.minY) == [146, 146, 146])
        #expect(few.frames.map(\.height) == [60, 60, 60])
        #expect(few.frames[0].minX == 6)
        #expect(abs(few.frames[2].maxX - 358) < 0.01)

        // 31 icons: 8 in a row are larger than 7 or 9 in a row would be.
        let many = try #require(large.numberedButtons(count: 31, hasReloadControl: true))
        #expect(many.frames.count == 31)
        #expect(many.frames[0] == CGRect(x: 6, y: 146, width: 44, height: 50.5))
        #expect(many.frames[8] == CGRect(x: 6, y: 196.5, width: 44, height: 50.5))
        #expect(many.frames[30] == CGRect(x: 270, y: 297.5, width: 44, height: 50.5))
        let reload = large.reloadControlFrame(in: .bottomRight)
        let margin = WidgetPictureElementsGeometry.buttonsMargin
        for (index, frame) in many.frames.enumerated() {
            #expect(CGRect(origin: .zero, size: large.size).insetBy(dx: margin - 0.01, dy: 0).contains(frame))
            #expect(!frame.intersects(many.geometry.pictureFrame.insetBy(dx: 0, dy: -margin + 0.01)))
            #expect(!frame.intersects(reload.insetBy(dx: 0.01, dy: 0.01)))
            for other in many.frames[(index + 1)...] {
                #expect(!frame.intersects(other.insetBy(dx: 0.01, dy: 0.01)))
            }
        }
        // Without the time, the buttons have its room as well.
        let withoutTime = try #require(large.numberedButtons(count: 31, hasReloadControl: false))
        #expect(abs(withoutTime.frames[0].width - 352.0 / 7) < 0.01)
        #expect(withoutTime.frames[0].height == 46)
        #expect(abs(withoutTime.frames[30].maxY - 376) < 0.01)

        // Beside a picture that is not as wide as the widget.
        let wide = WidgetPictureElementsGeometry(size: .init(width: 795, height: 378.5), aspectRatio: 1)
        let beside = try #require(wide.numberedButtons(count: 31, hasReloadControl: true))
        #expect(beside.geometry.pictureFrame == CGRect(x: 0, y: 0, width: 378.5, height: 378.5))
        #expect(beside.frames[0].origin == CGPoint(x: 384.5, y: 6))
        #expect(beside.frames[0].height == 60)
        #expect(abs(beside.frames[6].maxX - 789) < 0.01)
    }

    @Test func numberedButtonsNeedRoomForAFinger() {
        // 30 pt under the picture of a medium widget are not enough for a button.
        let medium = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 2.6)
        #expect(medium.numberedButtons(count: 3, hasReloadControl: true) == nil)
        #expect(medium.numberedButtons(count: 3, hasReloadControl: false) == nil)
        // Nor is the room of a large widget for a hundred of them.
        let large = WidgetPictureElementsGeometry(size: .init(width: 364, height: 382), aspectRatio: 2.6)
        #expect(large.numberedButtons(count: 100, hasReloadControl: true) == nil)
        #expect(large.numberedButtons(count: 0, hasReloadControl: true) == nil)
    }

    @Test func iconsAreNumberedTheWayThePictureIsRead() {
        let positions = [
            CGPoint(x: 0.8, y: 0.1), CGPoint(x: 0.2, y: 0.12), CGPoint(x: 0.5, y: 0.5),
            CGPoint(x: 0.1, y: 0.55), CGPoint(x: 0.3, y: 0.9),
        ]
        // Two rows of two, each from the left though its right icon is a little higher, then the last.
        #expect(WidgetPictureElementsGeometry.readingOrder(of: positions) == [1, 0, 3, 2, 4])
        #expect(WidgetPictureElementsGeometry.readingOrder(of: []).isEmpty)
        // Two icons in the same place keep the order of the card.
        #expect(WidgetPictureElementsGeometry.readingOrder(of: [.zero, .zero]) == [0, 1])
    }

    // MARK: - Reload control

    @Test func theReloadControlGoesToTheCornerWithTheMostRoom() {
        let geometry = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 2)
        // With nothing in the way, or the same room everywhere, it is at the bottom right.
        #expect(geometry.emptiestCorner(for: []) == .bottomRight)
        #expect(geometry.emptiestCorner(for: [CGPoint(x: 0.5, y: 0.5)]) == .bottomRight)
        #expect(geometry.reloadControlFrame(in: .bottomRight) == CGRect(x: 264, y: 136, width: 100, height: 34))

        // An icon in a corner of the picture sends it to the corner across.
        #expect(geometry.emptiestCorner(for: [CGPoint(x: 0.95, y: 0.9)]) == .topLeft)
        #expect(geometry.emptiestCorner(for: [CGPoint(x: 0.05, y: 0.1)]) == .bottomRight)
        #expect(
            geometry.emptiestCorner(for: [
                CGPoint(x: 0.95, y: 0.9), CGPoint(x: 0.05, y: 0.1), CGPoint(x: 0.95, y: 0.15),
            ]) == .bottomLeft
        )
        #expect(geometry.reloadControlFrame(in: .bottomLeft) == CGRect(x: 0, y: 136, width: 100, height: 34))
        #expect(geometry.reloadControlFrame(in: .topRight) == CGRect(x: 264, y: 0, width: 100, height: 34))
        #expect(geometry.reloadControlFrame(in: .topLeft) == CGRect(x: 0, y: 0, width: 100, height: 34))
        #expect(WidgetPictureElementsCorner.allCases.map(\.alignment) == [
            .bottomTrailing, .topTrailing, .bottomLeading, .topLeading,
        ])

        // It is never larger than the widget.
        let tiny = WidgetPictureElementsGeometry(size: .init(width: 60, height: 20), aspectRatio: 2)
        #expect(tiny.reloadControlFrame(in: .bottomRight) == CGRect(x: 0, y: 0, width: 60, height: 20))
    }

    /// A picture wider than the widget is tall leaves room above and below it. The reload control
    /// gets as much of that as it needs, on its side, so that it is not on the picture.
    @Test func thePictureMakesRoomForTheReloadControl() {
        // 30 pt are spare, less than the control is high: all of it goes to the side of the control.
        let medium = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 2.6)
        #expect(medium.pictureFrame == CGRect(x: 0, y: 15, width: 364, height: 140))
        #expect(medium.makingRoom(in: .topLeft).pictureFrame == CGRect(x: 0, y: 30, width: 364, height: 140))
        #expect(medium.makingRoom(in: .topRight).pictureFrame.minY == 30)
        #expect(medium.makingRoom(in: .bottomRight).pictureFrame == CGRect(x: 0, y: 0, width: 364, height: 140))
        // The icons move with the picture.
        #expect(medium.makingRoom(in: .topLeft).point(for: CGPoint(x: 0.5, y: 0.5)) == CGPoint(x: 182, y: 100))

        // 50 pt are spare: the control gets the 34 pt it needs, the rest stays on the other side.
        let taller = WidgetPictureElementsGeometry(size: .init(width: 364, height: 190), aspectRatio: 2.6)
        #expect(taller.makingRoom(in: .topLeft).pictureFrame.minY == 34)
        #expect(taller.makingRoom(in: .bottomLeft).pictureFrame.minY == 16)

        // Half of what is spare is enough for the control: the picture stays in the middle.
        let large = WidgetPictureElementsGeometry(size: .init(width: 364, height: 382), aspectRatio: 2)
        for corner in WidgetPictureElementsCorner.allCases {
            #expect(large.makingRoom(in: corner) == large)
        }

        // The same from side to side, for a picture that is narrower than the widget.
        let square = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 1)
        #expect(square.pictureFrame.minX == 97)
        #expect(square.makingRoom(in: .topLeft).pictureFrame == CGRect(x: 100, y: 0, width: 170, height: 170))
        #expect(square.makingRoom(in: .bottomRight).pictureFrame.minX == 94)

        // Laid out for another size, the picture is in the middle again.
        #expect(medium.makingRoom(in: .topLeft).resized(to: medium.size) == medium)
    }

    /// The corner is chosen with the picture where it will be once it has made room there.
    @Test func theCornerIsChosenWithThePictureMovedAway() {
        let geometry = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 2.6)
        // Icons in the top left and the bottom right, one 46 pt beside a control in the bottom left,
        // and one that would be 37 pt under a control in the top right with the picture in the
        // middle. With the picture moved down by the 15 pt it can, that one is 52 pt under it.
        let positions = [
            CGPoint(x: 0.1, y: 0.1), CGPoint(x: 0.9, y: 0.9), CGPoint(x: 0.4, y: 0.95), CGPoint(x: 0.9, y: 0.4),
        ]
        #expect(geometry.emptiestCorner(for: positions) == .topRight)
    }

    /// WidgetKit gives a tap to a control by its frame, so no icon's frame may reach into the reload
    /// control, however close the icon is to it.
    @Test(arguments: [CGSize(width: 170, height: 170), .init(width: 364, height: 170), .init(width: 342, height: 554)])
    func noTapAreaReachesIntoTheReloadControl(size: CGSize) {
        let geometry = WidgetPictureElementsGeometry(size: size, aspectRatio: 2.3)
        let points = Self.positions.map { geometry.point(for: $0) }
        for corner in WidgetPictureElementsCorner.allCases {
            let reserved = geometry.reloadControlFrame(in: corner)
            let areas = geometry.tapAreas(for: points, avoiding: reserved)
            for (index, area) in areas.enumerated() where !reserved.contains(points[index]) {
                let shared = area.intersection(reserved)
                #expect(shared.isNull || shared.width < 0.01 || shared.height < 0.01, "\(corner), icon \(index)")
                // What is left still has the icon in it.
                #expect(area.insetBy(dx: -0.01, dy: -0.01).contains(points[index]))
            }
        }
    }

    @Test func aTapAreaIsCutBackAlongTheSideThatLeavesItTheMost() throws {
        let geometry = WidgetPictureElementsGeometry(size: .init(width: 364, height: 170), aspectRatio: 2)
        let reserved = geometry.reloadControlFrame(in: .bottomRight)
        // Above and to the left of the control, much closer to its top than to its side.
        let point = CGPoint(x: 250, y: 130)
        let whole = try #require(geometry.tapAreas(for: [point]).first)
        let cut = try #require(geometry.tapAreas(for: [point], avoiding: reserved).first)
        #expect(whole.maxX > reserved.minX)
        // Losing what is right of the control's left edge costs less than losing what is below its top.
        #expect(abs(cut.maxX - reserved.minX) < 0.01)
        #expect(cut.maxY > reserved.minY)

        // Far from the control, nothing changes.
        let far = CGPoint(x: 60, y: 60)
        #expect(geometry.tapAreas(for: [far], avoiding: reserved) == geometry.tapAreas(for: [far]))
        // An icon under the control has no side to be cut back to.
        let under = CGPoint(x: 320, y: 155)
        #expect(geometry.tapAreas(for: [under], avoiding: reserved) == geometry.tapAreas(for: [under]))
    }
}
