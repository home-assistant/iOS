import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each of the developer tools' and discovery browsers' pages of the system pages' folder, in the
/// states the snapshot tests draw them, on the preview host, in a stack as the app pushes them or
/// as a sheet shows them.
enum SystemPagesToolsSnapshotPage: String, CaseIterable {
    /// The states, every entity.
    case states
    /// The states a link narrowed: a search and an attribute filter.
    case statesFiltered = "states-filtered"
    /// The states with nothing left by the search.
    case statesNoMatches = "states-no-matches"
    /// An entity's details.
    case state
    /// An entity the server does not know.
    case stateNotFound = "state-not-found"
    /// Setting an entity's state.
    case setState = "set-state"
    /// Setting a state the server refused.
    case setStateFailed = "set-state-failed"
    /// Setting a state with the entity still to pick.
    case setStatePick = "set-state-pick"
    /// The DHCP browser.
    case dhcp
    /// The DHCP browser a link opened on a device.
    case dhcpLinked = "dhcp-linked"
    /// The DHCP browser with nothing seen.
    case dhcpEmpty = "dhcp-empty"
    /// The SSDP browser.
    case ssdp
    /// A device's discovery information in the SSDP browser.
    case ssdpDiscovery = "ssdp-discovery"
    /// A nested part of a device's UPnP description.
    case ssdpRawData = "ssdp-raw-data"
    /// The Zeroconf browser.
    case zeroconf
    /// A service's discovery information in the Zeroconf browser.
    case zeroconfDiscovery = "zeroconf-discovery"
    /// The statistics, with what is wrong with some.
    case statistics
    /// The events, with who listens to what, and a filter that leaves one of them out.
    case events
    /// The sentences parser, with a language to choose and what it made of two sentences.
    case assist
    /// The actions in the visual editor, asked to perform one without its target.
    case actions
    /// The actions with nothing picked yet.
    case actionsEmpty = "actions-empty"
    /// What an action answered.
    case actionsResponse = "actions-response"

    var size: CGSize {
        switch self {
        case .events, .assist, .actions, .actionsResponse: CGSize(
                width: PanelSnapshotRenderer.phone.width,
                height: 1500
            )
        default: PanelSnapshotRenderer.phone
        }
    }

    @MainActor
    func view() -> some View {
        let host = DashboardSystemPagesPreviewHost()
        if self == .dhcpEmpty {
            host.subscriptionMessages[SystemPagesSubscription.dhcpDiscovery.call.key] = [["add": []]]
        }
        return NavigationStack {
            page(host)
        }
        .environmentObject(host.context)
    }

    @MainActor
    @ViewBuilder
    private func page(_ host: DashboardSystemPagesPreviewHost) -> some View {
        switch self {
        case .states:
            DashboardToolsStatesPage(host: host)
        case .statesFiltered:
            DashboardToolsStatesPage(host: host, link: ToolsStateLink(search: "light", attribute: "brightness:1*"))
        case .statesNoMatches:
            DashboardToolsStatesPage(host: host, link: ToolsStateLink(search: "nothing-like-this"))
        case .state:
            DashboardToolsStatePage(host: host, entityId: "light.ceiling")
        case .stateNotFound:
            DashboardToolsStatePage(host: host, entityId: "light.gone")
        case .setState:
            DashboardToolsSetStateView(host: host, entityId: "light.ceiling")
        case .setStatePick:
            DashboardToolsSetStateView(host: host, entityId: nil)
        case .setStateFailed:
            DashboardToolsSetStateView(host: host, entityId: "light.ceiling", failure: "Invalid state")
        case .dhcp, .dhcpEmpty:
            DashboardDHCPBrowserPage(host: host)
        case .dhcpLinked:
            DashboardDHCPBrowserPage(host: host, query: SystemPagesQuery("mac_address=b8:27:eb:12:34:56"))
        case .ssdp:
            DashboardSSDPBrowserPage(host: host)
        case .ssdpDiscovery:
            if let device = SystemPagesToolsFixtures.ssdpDevices.first.flatMap(SSDPDiscovery.init(value:)) {
                DashboardSSDPDiscoveryView(device: device)
            }
        case .ssdpRawData:
            DashboardDiscoveryRawDataView(
                title: "Raw data: serviceList",
                value: SystemPagesToolsFixtures.ssdpDevices.first?["upnp"]?["serviceList"] ?? .null
            )
        case .statistics:
            DashboardToolsStatisticsPage(host: host)
        case .events:
            DashboardEventsToolPage(
                host: host,
                subscribeTo: "state_changed",
                filter: "light.kitchen",
                isListening: true,
                showsListeners: true
            )
        case .assist:
            DashboardAssistToolPage(
                host: DashboardVoicePreviewHost(),
                sentences: "Turn on the ceiling light\nMake me a sandwich",
                parses: true
            )
        case .actions:
            DashboardActionsToolPage(
                host: host,
                call: ServerActionCall(value: ["action": "light.turn_on", "data": ["brightness_pct": 47]]),
                isYAML: false,
                performs: true
            )
        case .actionsEmpty:
            DashboardActionsToolPage(host: host, call: ServerActionCall(), isYAML: false)
        case .actionsResponse:
            DashboardActionsToolPage(
                host: host,
                call: ServerActionCall(value: [
                    "action": "weather.get_forecasts", "target": ["entity_id": "weather.home"],
                    "data": ["type": "daily"],
                ]),
                isYAML: true,
                performs: true
            )
        case .zeroconf:
            DashboardZeroconfBrowserPage(host: host)
        case .zeroconfDiscovery:
            if let service = SystemPagesToolsFixtures.zeroconfServices.first.flatMap(ZeroconfDiscovery.init(value:)) {
                DashboardZeroconfDiscoveryView(service: service)
            }
        }
    }
}
