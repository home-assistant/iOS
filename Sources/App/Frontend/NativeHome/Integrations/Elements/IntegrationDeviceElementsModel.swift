import HADashboardPanelsKit
import SwiftUI

/// Reads what the integrations of a device say of it, as the frontend's device page does when it
/// opens (`_getDeviceActions`, `_getDeviceAlerts`, the `ha-device-info-*` elements), and keeps
/// what the page then presents: a dialog, a question, or what the server refused.
@MainActor
final class IntegrationDeviceElementsModel<Host: DashboardIntegrationsHost>: ObservableObject {
    let host: Host
    let device: ConfigDevice
    let domains: [IntegrationDeviceDomain]

    @Published private(set) var zha: ZHADevice?
    @Published private(set) var zwaveJS: IntegrationZWaveJSDeviceState?
    @Published private(set) var matter: MatterNodeDiagnostics?
    /// Whether everything was asked for once: Matter's ping is offered before its node answers.
    @Published private(set) var isLoaded = false
    /// The action whose row presents what is below: the one that was last chosen. A sheet opens
    /// from the row that asked for it, which stays where it is while the others come and go (a
    /// Matter node's dialogs are listed once it has answered, after its ping).
    @Published private(set) var presenter: String?
    @Published var sheet: IntegrationDeviceSheet?
    @Published var confirmation: IntegrationConfirmation?
    @Published var error: String?

    init(host: Host, device: ConfigDevice, domains: [String]) {
        self.host = host
        self.device = device
        self.domains = IntegrationDeviceDomain.elements(of: domains)
        Task { [weak self] in
            await self?.load()
        }
    }

    /// Whether the device is reached through another (`via_device_id`), which Matter offers
    /// nothing for.
    var isBridged: Bool {
        device.viaDeviceId != nil
    }

    /// The device's lock entity and its event entities, when it has a lock.
    var lockEntities: (lock: String, events: [String])? {
        MatterLockEvent.entityIds(
            ofDevice: device.id,
            in: host.context.hass.entities.values.map { ($0.entityId, $0.deviceId) }
        )
    }

    /// Whether the device has a lock entity.
    var hasLock: Bool {
        lockEntities != nil
    }

    func load() async {
        for domain in domains {
            switch domain {
            case .zha: await loadZHA()
            case .zwaveJS: await loadZWaveJS()
            case .matter: await loadMatter()
            case .mqtt, .unknown: break
            }
        }
        isLoaded = true
    }

    private func loadZHA() async {
        guard let ieee = ZHADeviceAction.ieee(in: device.connections),
              case let .success(value) = await host.integrations(.zha(.device(ieee: ieee))) else {
            zha = nil
            return
        }
        zha = ZHADevice(value: value)
    }

    private func loadZWaveJS() async {
        guard case let .success(value) = await host.integrations(.common(.configEntries(domain: "zwave_js"))) else {
            zwaveJS = nil
            return
        }
        let entries = ConfigEntry.list(from: value)
        guard let entry = entries.first(where: { device.configEntries.contains($0.entryId) }) else {
            zwaveJS = nil
            return
        }
        var state = IntegrationZWaveJSDeviceState(
            entryId: entry.entryId,
            entryTitle: entry.title,
            hasMultipleEntries: entries.count > 1
        )
        if case let .success(value) = await host.integrations(.zwaveJS(.provisioningEntries(entryId: entry.entryId))) {
            state.provisioningEntry = ZWaveJSProvisioningEntry.list(from: value).first { $0.deviceId == device.id }
        }
        if case let .success(value) = await host.integrations(.zwaveJS(.nodeStatus(deviceId: device.id))) {
            state.node = ZWaveJSNode(value: value)
        }
        if case let .success(value) = await host.integrations(.zwaveJS(.nodeAlerts(deviceId: device.id))) {
            state.alerts = ZWaveJSNodeAlerts(value: value)
        }
        if state.node?.isControllerNode == true, state.node?.isReady == true,
           case let .success(value) = await host.integrations(.zwaveJS(.networkStatus(entryId: entry.entryId))) {
            state.supportsLongRange = ZWaveJSNetwork(value: value).controller.supportsLongRange
        }
        zwaveJS = state
    }

    private func loadMatter() async {
        guard !isBridged,
              case let .success(value) = await host.integrations(.matter(.nodeDiagnostics(deviceId: device.id))) else {
            matter = nil
            return
        }
        matter = MatterNodeDiagnostics(value: value)
    }

    /// The blocks the page draws, in the page's order; an integration with nothing to add is left
    /// out.
    ///
    /// - Parameter lastSeen: writes when a Zigbee device was last heard.
    func blocks(strings: DashboardIntegrationsStrings, lastSeen: (String) -> String) -> [IntegrationDeviceBlock] {
        domains.compactMap { domain -> IntegrationDeviceBlock? in
            switch domain {
            case .mqtt:
                return .mqtt(strings: strings.mqtt)
            case .zha:
                return zha.map { device in
                    .zha(
                        device,
                        lastSeen: device.lastSeen.flatMap { $0.isEmpty ? nil : lastSeen($0) },
                        strings: strings.zha
                    )
                }
            case .zwaveJS:
                return zwaveJS.map {
                    .zwaveJS($0, deviceId: device.id, hasLock: hasLock, strings: strings.zwaveJS, shared: strings)
                }
            case .matter:
                // The ping is offered at once; the rest once the node has answered.
                return .matter(
                    matter,
                    isBridged: isBridged,
                    isThreadLoaded: host.context.hass.components.contains("thread"),
                    lockEntityId: lockEntities?.lock,
                    strings: strings.matter
                )
            case .unknown:
                return nil
            }
        }
        .filter { !$0.isEmpty }
    }

    // MARK: What an action does

    /// Does what an action stands for, except going to a page, which the row does itself.
    ///
    /// - Parameter onRemoved: leaves the page of a device that is no longer there.
    func perform(
        _ action: IntegrationDeviceBlockAction,
        strings: DashboardIntegrationsStrings,
        onRemoved: @escaping @MainActor () -> Void
    ) {
        if case .link = action.kind {
            return
        }
        presenter = action.id
        switch action.kind {
        case .link:
            break
        case let .sheet(sheet):
            self.sheet = sheet
        case let .removeZHADevice(ieee):
            confirmation = IntegrationConfirmation(
                title: strings.zha.deviceInfoConfirmationsRemoveTitle,
                text: strings.zha.deviceInfoConfirmationsRemoveText,
                confirm: strings.remove
            ) { [weak self] in
                guard let self else {
                    return
                }
                switch await host.integrations(.zha(.removeDevice(ieee: ieee))) {
                case .success:
                    onRemoved()
                case let .failure(failure):
                    error = failure.message ?? strings.failedToLoad
                }
            }
        case let .unprovisionZWaveDevice(entryId, dsk):
            confirmation = IntegrationConfirmation(
                title: strings.zwaveJS.provisionedConfirmUnprovisionTitle,
                text: strings.zwaveJS.provisionedConfirmUnprovisionText,
                confirm: strings.remove
            ) { [weak self] in
                guard let self else {
                    return
                }
                let request = ZWaveJSServerRequest.unprovisionSmartStartNode(entryId: entryId, dsk: dsk, nodeId: nil)
                switch await host.integrations(.zwaveJS(request)) {
                case .success:
                    await load()
                case let .failure(failure):
                    error = failure.message ?? strings.failedToLoad
                }
            }
        }
    }
}
