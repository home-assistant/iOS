@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Where the profile picture is in a page's bar: at the very end of a bar across the top, whatever
/// the page adds after it, and before the page's actions in a bar at the side.
@MainActor
@Suite(.sharedState)
struct NativeTabBarProfileToolbarItemTests {
    @available(iOS 27.0, *)
    @Test func thePictureIsPinnedToTheEndOfABarAcrossTheTop() async throws {
        let (driver, profile) = try await show(hasVerticalBar: false)
        defer { driver.close() }

        let isPinned = await driver.waitUntil { pinnedTitles(driver) == [profile] }
        #expect(isPinned, "\(pinnedTitles(driver))")
        #expect(trailingTitles(driver) == ["Add"])
    }

    @available(iOS 27.0, *)
    @Test func thePictureComesFirstInABarAtTheSide() async throws {
        let (driver, profile) = try await show(hasVerticalBar: true)
        defer { driver.close() }

        let isFirst = await driver.waitUntil { trailingTitles(driver) == [profile, "Add"] }
        #expect(isFirst, "\(trailingTitles(driver))")
        #expect(pinnedTitles(driver).isEmpty)
    }

    /// A page with the picture and, after it, an action of its own.
    @available(iOS 27.0, *)
    private func show(hasVerticalBar: Bool) async throws -> (driver: SwiftUIScreenDriver, profile: String) {
        let viewModel = NativeTabBarViewModel.preview(suiteName: "NativeTabBarProfileToolbarItemTests")
        let profile = try #require(viewModel.profileItem)
        let driver = await SwiftUIScreenDriver.show(
            Color.clear
                .toolbar {
                    NativeTabBarProfileToolbarItem(
                        viewModel: viewModel,
                        profile: profile,
                        avatar: NativeTabBarAvatarImage.circular(nil, initial: "B", size: 24)
                    )
                    ToolbarItem(placement: .topBarTrailing) {
                        Button("Add") {}
                    }
                }
                .environment(\.nativeHomeHasVerticalBar, hasVerticalBar),
            size: CGSize(width: 390, height: 844)
        )
        // The picture has no title, only a label, which SwiftUI gives it once accessibility is on:
        // reading the labels turns it on.
        _ = await driver.accessibilityLabels()
        let title = viewModel.hasMultipleServers ? viewModel.sidebar.server.info.name : profile.title
        return (driver, title)
    }

    private func trailingTitles(_ driver: SwiftUIScreenDriver) -> [String] {
        titles(driver.navigationController?.topViewController?.navigationItem.trailingItemGroups ?? [])
    }

    private func pinnedTitles(_ driver: SwiftUIScreenDriver) -> [String] {
        let group = driver.navigationController?.topViewController?.navigationItem.pinnedTrailingGroup
        return titles(group.map { [$0] } ?? [])
    }

    private func titles(_ groups: [UIBarButtonItemGroup]) -> [String] {
        groups.flatMap(\.barButtonItems).compactMap { $0.accessibilityLabel ?? $0.title }
    }
}
