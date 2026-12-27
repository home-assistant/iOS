import Foundation
import HADashboardPanelsKit

/// What ``DashboardPanelsPreviewHost`` answers the integrations' panels with: each protocol's own
/// canned server, under its name. Nothing is sent anywhere; what was asked is kept, for a test to
/// read.
@MainActor
final class DashboardIntegrationsPreviewServer {
    /// What the server says to every request while it is set: to draw a failure.
    var refusal: DashboardPanelError?
    /// What the panels asked, oldest first.
    private(set) var requests: [IntegrationsServerRequest] = []
    /// What the panels subscribed to, oldest first.
    private(set) var subscriptions: [IntegrationsServerSubscription] = []
    /// The config entries the server has, which the panels ask for by domain.
    var configEntries: [HADashboardValue] = DashboardIntegrationsPreviewServer.configEntries

    let zha = DashboardZHAPreviewServer()
    let zwaveJS = DashboardZWaveJSPreviewServer()
    let matter = DashboardMatterPreviewServer()
    let thread = DashboardThreadPreviewServer()
    let bluetooth = DashboardBluetoothPreviewServer()
    let mqtt = DashboardMQTTPreviewServer()
    let lorawan = DashboardLoRaWANPreviewServer()
    let infrared = DashboardInfraredPreviewServer()
    let radioFrequency = DashboardRadioFrequencyPreviewServer()
    let serial = DashboardSerialPreviewServer()
    let modbus = DashboardModbusPreviewServer()

    init() {}

    /// The answer to a request, as a server would give it.
    func answer(_ request: IntegrationsServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        requests.append(request)
        if let refusal {
            return .failure(refusal)
        }
        return switch request {
        case let .common(.configEntries(domain)):
            .success(.array(configEntries.filter { $0["domain"]?.stringValue == domain }))
        case .common(.updateDevice):
            .success(.null)
        case let .zha(request): zha.answer(request)
        case let .zwaveJS(request): zwaveJS.answer(request)
        case let .matter(request): matter.answer(request)
        case let .thread(request): thread.answer(request)
        case let .bluetooth(request): bluetooth.answer(request)
        case let .mqtt(request): mqtt.answer(request)
        case let .lorawan(request): lorawan.answer(request)
        case let .infrared(request): infrared.answer(request)
        case let .radioFrequency(request): radioFrequency.answer(request)
        case let .serial(request): serial.answer(request)
        case let .modbus(request): modbus.answer(request)
        }
    }

    /// An entry of each protocol's integration, loaded.
    static let configEntries: [HADashboardValue] = [
        // The registries fixture's own Zigbee entry, so its devices count as this network's.
        entry("zha", domain: "zha", title: "ZBDongle-E"),
        entry("01ZWAVE", domain: "zwave_js", title: "Z-Wave JS"),
        entry("01MATTER", domain: "matter", title: "Matter"),
        entry("01THREAD", domain: "thread", title: "Thread"),
        entry("01OTBR", domain: "otbr", title: "Open Thread Border Router"),
        entry("01BT", domain: "bluetooth", title: "hci0 (00:1A:7D:DA:71:13)"),
        entry("01MQTT", domain: "mqtt", title: "Mosquitto broker"),
    ]

    private static func entry(_ id: String, domain: String, title: String) -> HADashboardValue {
        [
            "entry_id": .string(id), "domain": .string(domain), "title": .string(title), "source": "user",
            "state": "loaded", "supports_options": true, "supports_remove_device": false,
            "supports_unload": true, "supports_reconfigure": false, "supported_subentry_types": [:],
            "pref_disable_new_entities": false, "pref_disable_polling": false, "disabled_by": .null,
            "reason": .null, "error_reason_translation_key": .null, "error_reason_translation_placeholders": .null,
            "num_subentries": 0,
        ]
    }

    /// What the server sends to a subscription.
    func events(_ subscription: IntegrationsServerSubscription) -> AsyncStream<HADashboardValue> {
        subscriptions.append(subscription)
        if refusal != nil {
            return AsyncStream { $0.finish() }
        }
        return switch subscription {
        case let .zha(subscription): zha.events(subscription)
        case let .zwaveJS(subscription): zwaveJS.events(subscription)
        case let .matter(subscription): matter.events(subscription)
        case let .thread(subscription): thread.events(subscription)
        case let .bluetooth(subscription): bluetooth.events(subscription)
        case let .mqtt(subscription): mqtt.events(subscription)
        case let .lorawan(subscription): lorawan.events(subscription)
        }
    }
}
