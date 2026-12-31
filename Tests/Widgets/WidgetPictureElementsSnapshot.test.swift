@testable import HomeAssistant

import Shared
import SharedTesting

import SwiftUI
import Testing
import WidgetKit

/// Renders the picture elements widget in light and dark: the made-up flat of the gallery, the kinds
/// of icons a card can have, and what the widget says while it has nothing to draw.
struct WidgetPictureElementsSnapshotTests {
    private static let medium = CGSize(width: 364, height: 170)
    private static let large = CGSize(width: 364, height: 382)
    private static let extraLarge = CGSize(width: 628, height: 300)
    private static let extraLargePortrait = CGSize(width: 364, height: 788)

    @available(iOS 18, *)
    @MainActor @Test func systemMediumSnapshot() {
        assertSnapshots(of: WidgetPictureElementsSample.entry(size: Self.medium), size: Self.medium)
    }

    /// A wide picture in a tall widget keeps its shape, with the icons still on their rooms.
    @available(iOS 18, *)
    @MainActor @Test func systemLargeSnapshot() {
        assertSnapshots(of: WidgetPictureElementsSample.entry(size: Self.large), size: Self.large)
    }

    /// The sizes an iPad, a Mac and iOS 27 add.
    @available(iOS 18, *)
    @MainActor @Test(arguments: [extraLarge, extraLargePortrait])
    func extraLargeSnapshot(size: CGSize) {
        assertSnapshots(
            of: WidgetPictureElementsSample.entry(size: size),
            size: size,
            testName: "extraLargeSnapshot-\(Int(size.width))x\(Int(size.height))"
        )
    }

    /// The entry is laid out again in the size the widget really has, which is not always the one
    /// the timeline was made for.
    @available(iOS 18, *)
    @MainActor @Test func anEntryMadeForAnotherSizeSnapshot() {
        assertSnapshots(of: WidgetPictureElementsSample.entry(size: Self.large), size: Self.medium)
    }

    /// A light that is on, a light whose state is not a plain on or off, and an icon that opens the
    /// app at its entity instead of toggling it.
    @available(iOS 18, *)
    @MainActor @Test func otherKindsOfIconsSnapshot() throws {
        var entry = WidgetPictureElementsSample.entry(size: Self.medium)
        entry.card = .init(serverId: "server", dashboardPath: "plan", picture: "/local/plan.png")
        let kitchen = try #require(entry.controls.first { $0.entityId == "light.kitchen" })
        entry.states[kitchen.entityId] = .init(
            value: "Unavailable", domainState: .unavailable, rawState: "unavailable",
            deviceClass: nil, liveColorHex: nil, groupMemberDomain: nil
        )
        let bedroom = try #require(entry.controls.firstIndex { $0.entityId == "light.bedroom" })
        entry.controls[bedroom] = .init(
            id: "lock", entityId: "lock.front_door", name: "Front door", icon: "mdi:door",
            position: entry.controls[bedroom].position, action: .toggle
        )
        entry.states["lock.front_door"] = .init(
            value: "Locked", domainState: .locked, rawState: "locked",
            deviceClass: nil, liveColorHex: nil, groupMemberDomain: nil
        )
        assertSnapshots(of: entry, size: Self.medium)
    }

    /// The time the states were read, with the control that reads them again, in the corner that is
    /// the farthest from every icon.
    @available(iOS 18, *)
    @MainActor @Test(arguments: [medium, large])
    func lastUpdateTimeSnapshot(size: CGSize) {
        var entry = WidgetPictureElementsSample.entry(size: size)
        entry.statesDate = Date(timeIntervalSince1970: 1_700_000_000)
        entry.showLastUpdateTime = true
        assertSnapshots(
            of: entry,
            size: size,
            testName: "lastUpdateTimeSnapshot-\(Int(size.width))x\(Int(size.height))"
        )
    }

    /// A picture wider than the widget is tall moves away from the time, which is then on the room
    /// the picture leaves and not on the picture. The room has the colors of the edges next to it.
    @available(iOS 18, *)
    @MainActor @Test func thePictureMakesRoomForTheTimeSnapshot() {
        let size = CGSize(width: 300, height: 180)
        var entry = WidgetPictureElementsSample.entry(size: size)
        entry.edgeColors?.top = UIColor(red: 0.1, green: 0.15, blue: 0.3, alpha: 1)
        entry.edgeColors?.bottom = UIColor(red: 0.3, green: 0.15, blue: 0.1, alpha: 1)
        entry.statesDate = Date(timeIntervalSince1970: 1_700_000_000)
        entry.showLastUpdateTime = true
        assertSnapshots(of: entry, size: size)
    }

    /// The room the picture leaves in the colors of its left and right edges.
    @available(iOS 18, *)
    @MainActor @Test func aNarrowPictureSnapshot() {
        var entry = WidgetPictureElementsSample.entry(size: Self.medium)
        entry.edgeColors?.left = UIColor(red: 0.1, green: 0.15, blue: 0.3, alpha: 1)
        entry.edgeColors?.right = UIColor(red: 0.3, green: 0.15, blue: 0.1, alpha: 1)
        assertSnapshots(of: entry, size: CGSize(width: 364, height: 120))
    }

    /// A background chosen in the widget, instead of the colors of the picture.
    @available(iOS 18, *)
    @MainActor @Test func whiteBackgroundSnapshot() {
        var entry = WidgetPictureElementsSample.entry(size: Self.large)
        entry.background = .white
        entry.statesDate = Date(timeIntervalSince1970: 1_700_000_000)
        entry.showLastUpdateTime = true
        assertSnapshots(of: entry, size: Self.large)
    }

    /// The other way to lay it out: a number on each icon, and a button for each number in the room
    /// under the picture, with the time under the buttons.
    @available(iOS 18, *)
    @MainActor @Test func numberedButtonsSnapshot() {
        var entry = WidgetPictureElementsSample.entry(size: Self.large)
        entry.showNumberedButtons = true
        entry.statesDate = Date(timeIntervalSince1970: 1_700_000_000)
        entry.showLastUpdateTime = true
        assertSnapshots(of: entry, size: Self.large)
    }

    /// Icons that are on top of each other on the picture, each with a button of its own.
    @available(iOS 18, *)
    @MainActor @Test func manyNumberedButtonsSnapshot() {
        var entry = WidgetPictureElementsSample.entry(size: Self.large)
        entry.showNumberedButtons = true
        entry.controls = []
        entry.states = [:]
        for index in 0 ..< 26 {
            let entityId = index % 5 == 4 ? "cover.blind_\(index)" : "light.lamp_\(index)"
            let position = CGPoint(x: 0.08 + CGFloat(index % 9) * 0.1, y: 0.2 + CGFloat(index / 9) * 0.3)
            let state: Domain.State = index % 3 == 0 ? .on : .off
            entry.controls.append(.init(id: "\(index)", entityId: entityId, position: position, action: .toggle))
            entry.states[entityId] = WidgetEntityState(
                value: state.rawValue, domainState: state, rawState: state.rawValue,
                deviceClass: nil, liveColorHex: nil, groupMemberDomain: nil
            )
        }
        assertSnapshots(of: entry, size: Self.large)
    }

    /// A medium widget has no room for the buttons, so the icons stay where they can be tapped.
    @available(iOS 18, *)
    @MainActor @Test func numberedButtonsWithoutRoomSnapshot() {
        var entry = WidgetPictureElementsSample.entry(size: Self.medium)
        entry.showNumberedButtons = true
        assertSnapshots(of: entry, size: Self.medium, testName: "systemMediumSnapshot()")
    }

    /// Before the server has ever given the states there is no time to show, only the control.
    @available(iOS 18, *)
    @MainActor @Test func reloadControlWithoutATimeSnapshot() {
        var entry = WidgetPictureElementsSample.entry(size: Self.medium)
        entry.states = [:]
        entry.showLastUpdateTime = true
        assertSnapshots(of: entry, size: Self.medium)
    }

    /// A right-to-left language does not mirror the plan: every icon stays on its room.
    @available(iOS 18, *)
    @MainActor @Test func rightToLeftSnapshot() {
        var entry = WidgetPictureElementsSample.entry(size: Self.medium)
        entry.statesDate = Date(timeIntervalSince1970: 1_700_000_000)
        entry.showLastUpdateTime = true
        assertSnapshots(of: entry, size: Self.medium, layoutDirection: .rightToLeft)
    }

    /// What a freshly dropped widget shows before a card has been picked.
    @available(iOS 18, *)
    @MainActor @Test func notConfiguredSnapshot() {
        assertSnapshots(of: .init(), size: Self.medium)
    }

    /// A card is picked, but neither the server nor the last copy has its picture.
    @available(iOS 18, *)
    @MainActor @Test func unavailableSnapshot() {
        assertSnapshots(
            of: .init(card: .init(serverId: "server", dashboardPath: "plan", picture: "/local/plan.png")),
            size: Self.medium
        )
    }

    /// The dashboard no longer has the card that was picked.
    @available(iOS 18, *)
    @MainActor @Test func cardGoneSnapshot() {
        assertSnapshots(
            of: .init(
                card: .init(serverId: "server", dashboardPath: "plan", picture: "/local/plan.png"),
                isCardGone: true
            ),
            size: Self.medium
        )
    }

    @available(iOS 18, *)
    @MainActor
    private func assertSnapshots(
        of entry: WidgetPictureElementsEntry,
        size: CGSize,
        layoutDirection: LayoutDirection = .leftToRight,
        fileID: StaticString = #fileID,
        filePath: StaticString = #filePath,
        testName: String = #function,
        line: UInt = #line,
        column: UInt = #column
    ) {
        assertLightDarkSnapshots(
            of: WidgetPictureElementsView(entry: entry)
                // The container background of a widget is only drawn by WidgetKit.
                .background(entry.picture == nil ? Color(uiColor: .systemBackground) : entry.background.color)
                .environment(\.widgetFamily, size.height > size.width ? .systemLarge : .systemMedium)
                .environment(\.layoutDirection, layoutDirection)
                // The time reads the same wherever the test runs.
                .environment(\.timeZone, TimeZone(identifier: "UTC") ?? .current)
                .environment(\.locale, Locale(identifier: "en_US")),
            layout: .fixed(width: size.width, height: size.height),
            fileID: fileID,
            file: filePath,
            testName: testName,
            line: line,
            column: column
        )
    }
}
