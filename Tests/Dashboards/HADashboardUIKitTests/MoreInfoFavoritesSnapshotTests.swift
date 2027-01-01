#if os(iOS)
@testable import HADashboardUIKit
import SnapshotTesting
import SwiftUI
import Testing
import UIKit

/// The screens that edit an entity's favourites, in light and dark. Recorded like
/// `DashboardRendererSnapshotTests`.
@Suite(.serialized)
@MainActor
struct MoreInfoFavoritesSnapshotTests {
    private let context = DashboardSnapshotFixtures.context

    init() {
        HAThemeStore.current = nil
    }

    @Test func favoriteColors() async throws {
        let light = try #require(context.states.entity("light.desk"))
        await assertLightAndDark { DashboardMoreInfoFavoritesScreen(entity: light) }
    }

    @Test func favoritePositions() async throws {
        let cover = try #require(context.states.entity("cover.office_blinds"))
        await assertLightAndDark { DashboardMoreInfoFavoritesScreen(entity: cover) }
    }

    @Test func copyFavorites() async throws {
        let cover = try #require(context.states.entity("cover.office_blinds"))
        await assertLightAndDark { DashboardMoreInfoCopyFavoritesScreen(entity: cover) }
    }

    @Test func favoriteColor() async {
        await assertSheet(initial: .hs(hue: 200, saturation: 80))
    }

    @Test func favoriteTemperature() async {
        await assertSheet(initial: .temperature(kelvin: 4000))
    }

    private func assertSheet(initial: LightFavoriteColor, testName: String = #function) async {
        await assertLightAndDark(isStacked: false, testName: testName) {
            DashboardMoreInfoLightColorSheet(
                entity: context.states.observable(for: "light.desk"),
                title: "Edit favorite color",
                initial: initial
            ) { _ in }
        }
    }

    private func assertLightAndDark(
        isStacked: Bool = true,
        testName: String = #function,
        @ViewBuilder screen: () -> some View
    ) async {
        let settings = DashboardSnapshotFixtures.entitySettings
        context.loadEntitySettings = { settings[$0] ?? [:] }
        defer { context.loadEntitySettings = { settings[$0] } }
        let content = screen()
        let view = Group {
            if isStacked {
                NavigationStack { content }
            } else {
                content
            }
        }
        .environmentObject(context)
        .environment(\.locale, Locale(identifier: "en_US"))
        for style in [UIUserInterfaceStyle.light, .dark] {
            let image = await DashboardSnapshotRenderer.image(
                of: view,
                style: style,
                width: DashboardSnapshotRenderer.phone.width,
                height: DashboardSnapshotRenderer.phone.height
            )
            assertSnapshot(
                of: image,
                as: .image(precision: 0.99, perceptualPrecision: 0.98, scale: DashboardSnapshotRenderer.scale),
                named: style == .light ? "light" : "dark",
                testName: testName
            )
        }
    }
}
#endif
