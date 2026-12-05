import Foundation
@testable import HomeAssistant
@testable import Shared
import SwiftUI
import Testing
import UIKit

@MainActor
struct ManageStorageViewTests {
    private func makeViewModel() async -> ManageStorageViewModel {
        let viewModel = ManageStorageViewModel(
            paths: .rooted(at: URL(fileURLWithPath: "/tmp/manage-storage-snapshot")),
            isCatalyst: false,
            measurer: ManageStorageSampleMeasurer(),
            cleaner: ManageStorageSampleCleaner()
        )
        await viewModel.load()
        return viewModel
    }

    @Test func testUI() async throws {
        let viewModel = await makeViewModel()

        assertLightDarkSnapshots(
            of: NavigationView { ManageStorageView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    @Test func testUIFilteredToRemovableRows() async throws {
        let viewModel = await makeViewModel()
        viewModel.filter.onlyDeletable = true
        viewModel.sortOrder = .name

        assertLightDarkSnapshots(
            of: NavigationView { ManageStorageView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    @Test func testUIWithNoMatches() async throws {
        let viewModel = await makeViewModel()
        viewModel.filter.searchTerm = "zzzzz-no-such-row"

        assertLightDarkSnapshots(
            of: NavigationView { ManageStorageView(viewModel: viewModel) },
            drawHierarchyInKeyWindow: true
        )
    }

    /// A removable row's trash button asks first and confirming cleans that item; pulling the list
    /// down measures everything again.
    @Test func confirmingTheTrashButtonCleansTheItem() async throws {
        let measurer = ManageStorageMeasurerMock()
        let cleaner = ManageStorageCleanerMock()
        let viewModel = ManageStorageViewModel(
            paths: .rooted(at: URL(fileURLWithPath: "/tmp/manage-storage-driven")),
            isCatalyst: false,
            measurer: measurer,
            cleaner: cleaner
        )
        let items = ManageStorageInventory.items(
            paths: .rooted(at: URL(fileURLWithPath: "/tmp/manage-storage-driven")),
            isCatalyst: false
        )
        let item = try #require(items.first { $0.isDeletable })
        measurer.byteCounts[item.id] = 2048

        let driver = await SwiftUIScreenDriver.show(ManageStorageView(viewModel: viewModel))
        defer { driver.close() }
        await #expect(driver.waitUntil { !measurer.measured.isEmpty && !viewModel.isBusy })

        try await #require(driver.tapButton(
            titled: L10n.Settings.Debugging.ManageStorage.deleteAccessibilityLabel(item.title)
        ))
        await #expect(driver.waitUntil { driver.alert != nil })
        await driver.tapAlertButton(L10n.Settings.Debugging.ManageStorage.Confirm.deleteButton)
        await #expect(driver.waitUntil { cleaner.cleaned == [item.id] })

        let measuredBefore = measurer.measured.count
        try await #require(driver.pullToRefresh())
        await #expect(driver.waitUntil { measurer.measured.count > measuredBefore })
    }
}
