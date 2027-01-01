import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SwiftUI

/// A host whose Matter devices are added by the test: a device registry that gets a node, and a system
/// set-up that ends as it is told to. What does not matter to that is the preview host's.
@MainActor
final class MatterAddDeviceHost: DashboardIntegrationsHost {
    let base = DashboardIntegrationsPreviewFixtures.host()
    var devices: [HADashboardValue] = [MatterAddDeviceHost.device("old", node: "deviceid_1", name: "Old plug")]
    var entities: [HADashboardValue] = [MatterAddDeviceHost.entity("switch.old_plug", device: "old")]
    /// What an entity's entry says besides its id.
    var entries: [String: HADashboardValue] = [:]
    var readsDevices = true
    var datasets: [HADashboardValue] = []
    var automaticIds: [String: HADashboardValue] = [:]
    var commissionFailure: DashboardPanelError?
    var refusals: [String: DashboardPanelError] = [:]
    var threadRefusal: String?
    /// What the system's set-up ends with, and what happens on the server while it is up.
    var setUp: () -> Result<String?, DashboardPanelError> = { .success(nil) }
    /// Keeps the system's set-up up for as long as it takes.
    var whileSettingUp: () async -> Void = {}
    /// What happens while the Thread networks are listed, and while one is handed over.
    var whileListingNetworks: () async -> Void = {}
    var whileHandingOver: () async -> Void = {}
    private(set) var setUpCount = 0
    var canAddMatterDevices = true
    private(set) var handedOver: [HADashboardValue?] = []
    private(set) var registryRequests: [RegistriesServerRequest] = []
    private(set) var integrationRequests: [IntegrationsServerRequest] = []
    private var listeners: [String: [AsyncStream<HADashboardValue>.Continuation]] = [:]

    nonisolated static func device(
        _ id: String,
        node: String,
        name: String,
        area: String? = nil
    ) -> HADashboardValue {
        .object([
            "id": .string(id),
            "name": .string(name),
            "area_id": area.map(HADashboardValue.string) ?? .null,
            "identifiers": .array([.array(["matter", .string(node)])]),
        ])
    }

    nonisolated static func entity(
        _ id: String,
        device: String,
        category: String? = nil
    ) -> HADashboardValue {
        .object([
            "entity_id": .string(id),
            "device_id": .string(device),
            "platform": "matter",
            "entity_category": category.map(HADashboardValue.string) ?? .null,
        ])
    }

    /// How many are listening to a registry: a change before that is not heard.
    func listenerCount(_ event: String) -> Int {
        listeners[event]?.count ?? 0
    }

    func fire(_ event: String) {
        listeners[event]?.forEach { $0.yield(["event_type": .string(event)]) }
    }

    func events(ofType eventType: String) -> AsyncStream<HADashboardValue> {
        AsyncStream { listeners[eventType, default: []].append($0) }
    }

    func config(_ request: ConfigServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        switch request {
        case .devices: readsDevices ? .success(.array(devices)) : .failure(DashboardPanelError(message: nil))
        case .entities: .success(.array(entities))
        default: await base.config(request)
        }
    }

    func registries(_ request: RegistriesServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        registryRequests.append(request)
        switch request {
        case let .entity(entityId):
            return .success(entries[entityId] ?? .object(["entity_id": .string(entityId)]))
        case .automaticEntityIds:
            return .success(.object(automaticIds))
        case .updateDevice:
            return refusals["device"].map(Result.failure) ?? .success(.null)
        case .updateEntity:
            return refusals["entity"].map(Result.failure) ?? .success(.null)
        default:
            return .success(.null)
        }
    }

    func integrations(_ request: IntegrationsServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        integrationRequests.append(request)
        switch request {
        case .matter(.commission):
            return commissionFailure.map(Result.failure) ?? .success(.null)
        case .thread(.listDatasets):
            await whileListingNetworks()
            return .success(["datasets": .array(datasets)])
        case .thread(.datasetTLV):
            return .success(["tlv": "0e08"])
        default:
            return .success(.null)
        }
    }

    func handOverThreadNetwork(_ network: HADashboardValue?) async -> String? {
        handedOver.append(network)
        await whileHandingOver()
        return threadRefusal
    }

    func addMatterDevice() async -> Result<String?, DashboardPanelError> {
        setUpCount += 1
        await whileSettingUp()
        return setUp()
    }

    // MARK: The preview host's

    var context: DashboardContext { base.context }
    var storageKey: String { base.storageKey }
    var isShowingMapOverview = false
    var lastHistoryTarget: HistoryTarget?
    var energyPreferences: EnergyDashboardPreferences { base.energyPreferences }
    var currency: String? { base.currency }
    var discoveredFlowIds: [String] { [] }

    /// Where the pages of a flow lead, each of which is given what surrounds it.
    var destination = DashboardConfigDestination.none

    func surroundings() -> some ViewModifier {
        base.surroundings().concat(Destination(destination: destination))
    }

    private struct Destination: ViewModifier {
        let destination: DashboardConfigDestination

        func body(content: Content) -> some View {
            content.environment(\.dashboardConfigDestination, destination)
        }
    }

    func presentations(transitionNamespace: Namespace.ID) -> some ViewModifier {
        base.presentations(transitionNamespace: transitionNamespace)
    }

    func viewPicker(
        title: String,
        views: [DashboardViewChoice],
        selection: String,
        onSelect: @escaping (String) -> Void
    ) -> some ViewModifier {
        base.viewPicker(title: title, views: views, selection: selection, onSelect: onSelect)
    }

    func presentUnavailable(_ name: String) {}
    func history(of entityIds: [String], in interval: DateInterval) async -> [String: [DashboardHistoryPoint]]? { nil }
    func logbook(of entityIds: [String], in interval: DateInterval) async -> [HADashboardValue]? { nil }
    func energyChanges(of statisticIds: [String], in interval: DateInterval, period: EnergyPeriod) async
        -> EnergyChanges? { nil }
    func energyChanges(of statisticIds: [String], in range: EnergyDateRange, period: EnergyStatisticsPeriod) async
        -> EnergyChanges? { nil }
    func energyInfo() async -> EnergyInfo { await base.energyInfo() }
    func statisticsMetadata(of statisticIds: [String]) async -> [String: (name: String?, unit: String?)] { [:] }
    func browseMedia(player: MediaBrowsePlayer, item: MediaBrowseItem?) async
        -> Result<MediaBrowseItem, DashboardPanelError> { .failure(DashboardPanelError(message: nil)) }
    func resolveMedia(contentId: String) async -> Result<ResolvedMedia, DashboardPanelError> {
        .failure(DashboardPanelError(message: nil))
    }

    func serverURL(_ path: String) async -> URL? { nil }
    func profile(_ request: ProfileServerRequest) async -> Result<HADashboardValue, DashboardPanelError> {
        .success(.null)
    }

    func logOut() {}
    func repairs() async -> RepairsPage? { nil }
    func setIgnored(_ isIgnored: Bool, issue: RepairsIssue) async -> String? { nil }
    func discoveredDevices() async -> DiscoveredDevicesPage { await base.discoveredDevices() }
    func ignore(_ row: DiscoveredDeviceRow) async -> String? { nil }
    func integrationsEvents(_ subscription: IntegrationsServerSubscription) -> AsyncStream<HADashboardValue> {
        AsyncStream { $0.finish() }
    }
}
