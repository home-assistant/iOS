#if os(iOS)
import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
import HAKit
@testable import HomeAssistant
import SharedTesting
import SwiftUI
import Testing

/// Draws what the integrations' panels add to an integration's page and to a device's page, on
/// the fixture host, in light and dark. Recorded as the other pages are: on an iPhone 17 simulator
/// running iOS 27.2. The answers are the frontend's types; no radio, Matter server or broker
/// stands behind them.
@Suite(.serialized, .sharedState)
@MainActor
struct IntegrationElementsSnapshotTests {
    private static let suite = "IntegrationElementsSnapshotTests"

    init() {
        IntegrationsSnapshot.setUp()
    }

    private func view(_ page: some View, host: DashboardPanelsPreviewHost) -> some View {
        NavigationStack {
            page
        }
        .integrationsDestination(host: host)
        .environment(\.dashboardIntegrationElements, .integrations(host: host))
        .environmentObject(host.context)
    }

    private func sections(
        _ device: ConfigDevice,
        domains: [String],
        host: DashboardPanelsPreviewHost
    ) -> some View {
        view(
            List {
                IntegrationDeviceSections(host: host, device: device, domains: domains)
            }
            .listStyle(.insetGrouped)
            .navigationTitle(device.displayName ?? "")
            .navigationBarTitleDisplayMode(.inline),
            host: host
        )
    }

    @Test func integrationPage() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            view(DashboardIntegrationPage(host: host, domain: "zha"), host: host),
            suite: Self.suite,
            named: "integrationPage"
        )
    }

    @Test func integrationPageOfAProtocolThatIsNotSetUp() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            view(
                List {
                    IntegrationPageSection(host: host, domain: "zwave_js", entries: [])
                }
                .listStyle(.insetGrouped),
                host: host
            ),
            suite: Self.suite,
            named: "integrationPageSection"
        )
    }

    @Test func devicePage() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        // The registry's fixture devices have no Zigbee address: the page is drawn with a block
        // that says which integrations it was asked for, where the integrations' own would be.
        let page = NavigationStack {
            DashboardDevicePage(host: host, deviceId: "desk_bulb")
        }
        .environment(\.dashboardIntegrationElements, DashboardIntegrationElements(devicePage: { device, domains in
            AnyView(Section("Zigbee info") {
                LabeledContent(device.id, value: domains.joined(separator: ", "))
            })
        }))
        .environmentObject(host.context)
        await IntegrationsSnapshot.assert(page, suite: Self.suite, named: "devicePage")
    }

    @Test func zigbeeDevice() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let device = ConfigDevice(
            id: "zha-plug",
            name: "Coffee machine plug",
            connections: [["zigbee", DashboardZHAPreviewFixtures.plugIEEE]]
        )
        await IntegrationsSnapshot.assert(
            sections(device, domains: ["zha", "mqtt"], host: host),
            suite: Self.suite,
            named: "zigbeeDevice"
        )
    }

    @Test func zwaveDevice() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.nodeStatus = [
            "node_id": 5, "ready": true, "status": 4, "is_secure": true, "zwave_plus_version": 2,
            "highest_security_class": 1, "is_controller_node": false, "has_firmware_update_cc": true,
        ]
        host.integrationsServer.zwaveJS.nodeAlerts = [
            "is_embedded": false,
            "comments": [["level": "warning", "text": "This device needs firmware 1.3 or newer to report power."]],
        ]
        let device = ConfigDevice(
            id: "zwave-5",
            name: "Smart Switch 7",
            configEntries: [DashboardZWaveJSPreviewFixtures.entryId]
        )
        await IntegrationsSnapshot.assert(
            sections(device, domains: ["zwave_js"], host: host),
            suite: Self.suite,
            named: "zwaveDevice"
        )
    }

    @Test func zwaveController() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.nodeStatus = [
            "node_id": 1, "ready": true, "status": 4, "is_secure": .null, "zwave_plus_version": .null,
            "highest_security_class": .null, "is_controller_node": true, "has_firmware_update_cc": false,
        ]
        let device = ConfigDevice(
            id: "zwave-1",
            name: "Z-Wave stick",
            configEntries: [DashboardZWaveJSPreviewFixtures.entryId]
        )
        await IntegrationsSnapshot.assert(
            sections(device, domains: ["zwave_js"], host: host),
            suite: Self.suite,
            named: "zwaveController"
        )
    }

    @Test func matterDevice() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            sections(ConfigDevice(id: "matter-12", name: "Hallway bulb"), domains: ["matter"], host: host),
            suite: Self.suite,
            named: "matterDevice"
        )
    }

    @Test func matterLock() async throws {
        // A lock that was locked, after a wrong PIN and an unlocking, with an event the page does
        // not list.
        let now = DashboardSystemPreviewServer.now
        var hass = DashboardIntegrationsPreviewFixtures.hass
        let ids = ["lock.front_door", "event.front_door_operation", "event.front_door_alarm", "event.front_door_door"]
        for id in ids {
            hass.entities[id] = DashboardEntityRegistryEntry(entityId: id, deviceId: "matter-lock", platform: "matter")
        }
        func state(_ id: String, _ state: String, secondsAgo: TimeInterval, event: String? = nil) throws -> HAEntity {
            try HAEntity(
                entityId: id,
                state: state,
                lastChanged: now.addingTimeInterval(-secondsAgo),
                lastUpdated: now,
                attributes: event.map { ["event_type": $0] } ?? [:],
                context: .init(id: id, userId: nil, parentId: nil)
            )
        }
        let states = try [
            state(ids[0], "locked", secondsAgo: 300),
            state(ids[1], "2026-12-22T10:00:00", secondsAgo: 3600, event: "unlock"),
            state(ids[2], "2026-12-21T09:00:00", secondsAgo: 90000, event: "invalid_pin"),
            state(ids[3], "2026-12-22T11:00:00", secondsAgo: 60, event: "door_open"),
        ]
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: states),
            describer: DashboardPreviewFixtures.describer
        )
        let host = DashboardPanelsPreviewHost(context: context)
        await IntegrationsSnapshot.assert(
            sections(ConfigDevice(id: "matter-lock", name: "Front door"), domains: ["matter"], host: host),
            suite: Self.suite,
            named: "matterLock",
            size: CGSize(width: 402, height: 1300)
        )
    }

    @Test func matterLockUsers() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        await IntegrationsSnapshot.assert(
            view(MatterLockManageSheet(host: host, entityId: "lock.front_door"), host: host),
            suite: Self.suite,
            named: "matterLockUsers"
        )
    }

    @Test func matterLockWithoutUserManagement() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.matter.lockInfo = ["supports_user_management": false, "supported_credential_types": []]
        await IntegrationsSnapshot.assert(
            view(MatterLockManageSheet(host: host, entityId: "lock.front_door"), host: host),
            suite: Self.suite,
            named: "matterLockWithoutUserManagement"
        )
    }

    @Test func matterLockNewUser() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        let lock = MatterLockInfo(value: DashboardMatterPreviewFixtures.lockInfo)
        await IntegrationsSnapshot.assert(
            view(
                MatterLockUserEditPage(host: host, entityId: "lock.front_door", lock: lock, user: nil, onSaved: {}),
                host: host
            ),
            suite: Self.suite,
            named: "matterLockNewUser"
        )
    }

    @Test func zwaveNodeStatistics() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.nodeStatistics = [
            "event": "statistics updated", "source": "node", "node_id": 5, "commands_tx": 1284, "commands_rx": 3021,
            "commands_dropped_tx": 3, "commands_dropped_rx": 0, "timeout_response": 2, "rtt": 38.4, "rssi": -67,
            "lwr": [
                "protocol_data_rate": 3, "repeaters": ["zha_coordinator"], "rssi": -71, "repeater_rssi": [-64],
                "route_failed_between": .null,
            ],
            "nlwr": [
                "protocol_data_rate": 2, "repeaters": [], "rssi": 127, "repeater_rssi": [],
                "route_failed_between": ["zha_coordinator", "missing"],
            ],
        ]
        await IntegrationsSnapshot.assert(
            view(ZWaveJSNodeStatisticsSheet(host: host, deviceId: "zwave-5"), host: host),
            suite: Self.suite,
            named: "zwaveNodeStatistics",
            size: CGSize(width: 402, height: 1500)
        )
    }
}
#endif
