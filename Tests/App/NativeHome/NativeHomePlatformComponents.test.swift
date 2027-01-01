import Foundation
import HADashboardPanelsKit
import HADesignSystemKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// "Use platform components" of the Native UI configuration: its switch, and what the native pages
/// draw with it on and off.
///
/// `.sharedState`: the view model reads the server from its own tasks, which see the shared
/// `Current` the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct NativeHomePlatformComponentsTests {
    private func withConfiguration(_ body: (NativeHomeConfiguration) async throws -> Void) async throws {
        let name = "NativeHomePlatformComponentsTests.\(UUID().uuidString)"
        let defaults = try #require(UserDefaults(suiteName: name))
        defer { defaults.removePersistentDomain(forName: name) }
        try await body(NativeHomeConfiguration(defaults: defaults))
    }

    /// How many of the system's sliders a page with one slider shows.
    private func systemSliders(_ configuration: NativeHomeConfiguration) async -> Int {
        let viewModel = await NativeHomeStubServer
            .install(reply: NativeHomeStubServer.homeReply(isAdmin: true))
            .loadedViewModel()
        let driver = await SwiftUIScreenDriver.show(
            HASlider(value: 40, label: "Volume") { _ in }
                .modifier(NativeHomeSurroundings(viewModel: viewModel, configuration: configuration)),
            size: CGSize(width: 390, height: 600),
            inNavigationStack: false
        )
        defer { driver.close() }
        return driver.views(of: UISlider.self).count
    }

    @Test func thePagesDrawTheFrontendsComponentsUntilAskedOtherwise() async throws {
        try await withConfiguration { configuration in
            await #expect(systemSliders(configuration) == 0)
        }
    }

    @Test func thePagesDrawTheSystemsComponentsWhenAskedTo() async throws {
        try await withConfiguration { configuration in
            configuration.usesPlatformComponents = true

            await #expect(systemSliders(configuration) == 1)
        }
    }

    /// The whole configuration screen, tall enough for the switch and its footer at the end.
    private func assertConfigurationSnapshots(
        of configuration: NativeHomeConfiguration,
        testName: String = #function
    ) {
        assertLightDarkSnapshots(
            of: NavigationView { NativeHomeConfigurationView(configuration: configuration) },
            drawHierarchyInKeyWindow: true,
            layout: .fixed(width: 390, height: 1300),
            testName: testName
        )
    }

    @Test func configurationWithTheSwitchOff() async throws {
        try await withConfiguration { configuration in
            assertConfigurationSnapshots(of: configuration)
        }
    }

    @Test func configurationWithTheSwitchOn() async throws {
        try await withConfiguration { configuration in
            configuration.usesPlatformComponents = true

            assertConfigurationSnapshots(of: configuration)
        }
    }

    @Test func theConfigurationHasASwitchForThem() async throws {
        try await withConfiguration { configuration in
            let driver = await SwiftUIScreenDriver.show(NativeHomeConfigurationView(configuration: configuration))
            defer { driver.close() }
            let switches = driver.views(of: UISwitch.self)
            // After the one for swiping between views.
            #expect(switches.count == 2)
            let control = try #require(switches.last)
            #expect(!control.isOn)

            control.setOn(true, animated: false)
            control.sendActions(for: .valueChanged)

            await #expect(driver.waitUntil { configuration.usesPlatformComponents })
            #expect(configuration.swipesBetweenViews)
        }
    }

    @Test func theConfigurationHasASwitchForSwipingBetweenViews() async throws {
        try await withConfiguration { configuration in
            let driver = await SwiftUIScreenDriver.show(NativeHomeConfigurationView(configuration: configuration))
            defer { driver.close() }
            let control = try #require(driver.views(of: UISwitch.self).first)
            #expect(control.isOn)

            control.setOn(false, animated: false)
            control.sendActions(for: .valueChanged)

            await #expect(driver.waitUntil { !configuration.swipesBetweenViews })
            #expect(!configuration.usesPlatformComponents)
        }
    }
}
