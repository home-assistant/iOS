import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each of the settings' pages about the home's registries the snapshot tests draw, on the
/// fixture host over ``DashboardConfigPreviewFixtures``, once it has read what it shows.
enum DashboardConfigSnapshotPage: String, CaseIterable {
    case areas
    case area
    case devices
    case device
    case deviceActivity
    case entities
    case integrations
    case integration
    case integrationTotals
    case automations
    case automationsOfBlueprint
    case automation
    case scenes
    case scripts
    /// What the three lists show while there is none.
    case automationsEmpty
    case helpers
    case labels
    case categories
    case tags
    case people
    case zones
    case users

    /// The page on a host of its own, in a stack, as the app pushes it.
    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardPanelsPreviewHost(context: DashboardConfigPreviewFixtures.context)
        NavigationStack {
            switch self {
            case .areas:
                DashboardAreasPage(host: host)
            case .area:
                DashboardAreaPage(host: host, areaId: "living_room")
            case .devices:
                DashboardDevicesPage(host: host)
            case .device:
                DashboardDevicePage(host: host, deviceId: "ceiling_light")
            case .deviceActivity:
                // At a fixed time: the page's own is of the last day.
                let now = Date(timeIntervalSince1970: 1_780_000_000)
                List {
                    DashboardDeviceActivitySection(
                        deviceId: "ceiling_light",
                        events: DashboardPanelsPreviewFixtures.logbook(
                            of: ["light.ceiling"],
                            in: DateInterval(start: now.addingTimeInterval(-86400), end: now)
                        ),
                        now: now
                    ) { _ in }
                    DashboardDeviceActivitySection(deviceId: "floor_lamp", events: [], now: now) { _ in }
                }
            case .entities:
                DashboardEntitiesPage(host: host)
            case .integrations:
                DashboardIntegrationsPage(host: host)
            case .integration:
                DashboardIntegrationPage(host: host, domain: "zha")
            case .integrationTotals:
                HAInsetList {
                    DashboardIntegrationTotalsSection(
                        host: host,
                        domain: "hue",
                        registries: ConfigRegistries(
                            devices: [
                                ConfigDevice(id: "lamp", name: "Lamp", configEntries: ["hue"]),
                                ConfigDevice(id: "plug", name: "Plug", configEntries: ["hue2"]),
                                ConfigDevice(id: "scenes", name: "Scenes", configEntries: ["hue2"], isService: true),
                            ],
                            entities: [
                                ConfigEntity(entityId: "light.lamp", platform: "hue", configEntryId: "hue"),
                                ConfigEntity(entityId: "switch.plug", platform: "hue", configEntryId: "hue2"),
                            ],
                            configEntries: [
                                ConfigEntry(entryId: "hue", domain: "hue", title: "Hue"),
                                ConfigEntry(entryId: "hue2", domain: "hue", title: "Hue upstairs"),
                            ]
                        )
                    )
                }
            case .automations:
                DashboardAutomationsPage(host: host, kind: .automation)
            case .automationsOfBlueprint:
                DashboardAutomationsPage(
                    host: host,
                    kind: .automation,
                    blueprint: "homeassistant/motion_light.yaml"
                )
            case .automation:
                DashboardAutomationDetailPage(host: host, entityId: "automation.morning_lights")
            case .scenes:
                DashboardAutomationsPage(host: host, kind: .scene)
            case .scripts:
                DashboardAutomationsPage(host: host, kind: .script)
            case .automationsEmpty:
                HAInsetList {
                    DashboardAutomationsEmptyView(kind: .automation, version: nil)
                    DashboardAutomationsEmptyView(kind: .scene, version: nil)
                    DashboardAutomationsEmptyView(kind: .script, version: nil)
                }
            case .helpers:
                DashboardHelpersPage(host: host)
            case .labels:
                DashboardLabelsPage(host: host)
            case .categories:
                DashboardCategoriesPage(host: host, scope: .automation)
            case .tags:
                DashboardTagsPage(host: host)
            case .people:
                DashboardPeoplePage(host: host)
            case .zones:
                DashboardZonesPage(host: host)
            case .users:
                DashboardUsersPage(host: host)
            }
        }
        .environmentObject(host.context)
    }

    /// How much of the page is drawn: a phone's screen, or all of a long page.
    var size: CGSize {
        switch self {
        case .area: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1500)
        case .device: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1500)
        case .automationsEmpty: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1800)
        case .entities, .devices: CGSize(width: PanelSnapshotRenderer.phone.width, height: 1800)
        default: PanelSnapshotRenderer.phone
        }
    }
}
