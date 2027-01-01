// swiftformat:disable hoistAwait hoistTry
#if os(iOS)
import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing
import UIKit

/// Uses the LoRaWAN panel's pages as a person would.
@Suite(.serialized, .sharedState)
@MainActor
struct LoRaWANPagesTests {
    private func driver(_ route: LoRaWANRoute, on host: DashboardPanelsPreviewHost? = nil) -> IntegrationPageDriver {
        IntegrationPageDriver(host: host) { host in
            NavigationStack {
                LoRaWANRouteView(route: route, host: host)
            }
        }
    }

    private func presents(_ driver: IntegrationPageDriver) async -> Bool {
        await driver.screen.waitUntil(timeout: 20) {
            driver.screen.window.rootViewController?.presentedViewController != nil
        }
    }

    @Test func theOverviewLeadsToTheDevices() async {
        let driver = driver(.overview)
        defer { driver.screen.close() }

        #expect(await driver.says("2 connections"))
        #expect(await driver.says("5 devices"))
        #expect(driver.host.integrationsServer.subscriptions == [.lorawan(.devices)])
        #expect(await driver.tap(FrontendStrings.uiPanelConfigLorawanOverviewShowMap))
        #expect(await driver.says("0016c001f1500001"))
    }

    /// A device an integration set up leads to its page; what another is, the network says.
    @Test func aDeviceNobodySetUpOpensWhatTheNetworkKnows() async {
        let driver = driver(.devices(connection: nil, isGroupedByConnection: false))
        defer { driver.screen.close() }

        #expect(await driver.tap("Field gate"))

        #expect(await presents(driver))
    }

    /// The fixture draws no device's page: the host is told of the one that was asked for.
    @Test func aDeviceThatIsSetUpLeadsToItsPage() async {
        let driver = driver(.devices(connection: nil, isGroupedByConnection: false))
        defer { driver.screen.close() }

        #expect(await driver.tap("Water trough"))

        #expect(await driver.screen.waitUntil(timeout: 20) { !driver.host.unavailable.isEmpty })
        #expect(driver.screen.window.rootViewController?.presentedViewController == nil)
    }

    @Test func aRefusedSubscriptionIsTriedAgain() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.refusal = DashboardPanelError(message: "Unknown command.")
        let driver = driver(.connections, on: host)
        defer { driver.screen.close() }
        #expect(await driver.says(FrontendStrings.uiPanelConfigLorawanOverviewLoadError))

        host.integrationsServer.refusal = nil
        #expect(await driver.tap(FrontendStrings.uiCommonRetry))

        #expect(await driver.says("Farm ChirpStack"))
        #expect(host.integrationsServer.subscriptions.count == 2)
    }

    /// Only the integration behind each device is missing when the registries cannot be read.
    @Test func theIntegrationBehindADeviceIsFound() async throws {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let model = LoRaWANPanelModel()
        let devices = LoRaWANNetwork(value: DashboardLoRaWANPreviewServer.network).devices
        let trough = try #require(devices.first { $0.name == "Water trough" })
        host.integrationsServer.refusal = DashboardPanelError(message: nil)
        await model.loadDomains(on: host)
        #expect(model.domains[trough] == nil)

        host.integrationsServer.refusal = nil
        await model.loadDomains(on: host)
        #expect(model.domains[trough] == "dragino")
        // Nothing is known of it now: what was when it was opened stays.
        #expect(model.current(trough) == trough)
    }

    @Test func whyADeviceIsNotSetUpIsSaid() {
        let explained: [LoRaWANDeviceSupport] = [.missingIdentity, .integrationNotConfigured, .unsupportedModel]
        #expect(Set(explained.compactMap(\.explanation)).count == 3)
        #expect(LoRaWANDeviceSupport.supported.explanation == nil)
        #expect(LoRaWANDeviceSupport.unknown.explanation == nil)
    }
}
#endif
