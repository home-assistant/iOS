import Foundation
import HADashboardPanelsKit

/// The home the previews and tests of the integrations' panels are drawn over: the settings
/// pages' fixture home, administered by its user, with the protocols' integrations loaded.
@MainActor
enum DashboardIntegrationsPreviewFixtures {
    /// The integrations the fixture server has loaded, besides the settings pages' own.
    static let components: Set<String> = [
        "zha", "zwave_js", "matter", "thread", "otbr", "bluetooth", "mqtt", "usb", "modbus", "lorawan",
        "radio_frequency", "infrared", "esphome",
    ]

    /// What the fixture server calls the parts of the panels it names itself.
    static let translations: [String: String] = [
        "component.zha.config_panel.zha_alarm_options.title": "Alarm control panel options",
        "component.zha.config_panel.zha_alarm_options.alarm_master_code": "Master code",
        "component.zha.config_panel.zha_alarm_options.alarm_failed_tries": "Failed tries before triggering",
        "component.zha.config_panel.zha_alarm_options.alarm_arm_requires_code": "Code required to arm",
    ]

    static let hass: HomeAssistantSnapshot = {
        var hass = DashboardConfigPreviewFixtures.hass
        hass.components.formUnion(components)
        hass.user = DashboardUser(id: "user", name: "Bruno", isAdmin: true)
        // Infrared and radio frequency have no list of their own to ask the server for (or only
        // part of one): their pages read the entities, so the home has a few.
        let formatter = ISO8601DateFormatter()
        let used = formatter.string(from: DashboardSystemPreviewServer.now.addingTimeInterval(-2 * 3600))
        let proxies: [(id: String, device: String?, name: String, deviceClass: String, state: String)] = [
            ("infrared.living_room_emitter", "ir-1", "Emitter", "emitter", used),
            ("infrared.living_room_receiver", "ir-1", "Receiver", "receiver", "unknown"),
            ("infrared.bedroom_blaster", nil, "Bedroom blaster", "emitter", "unavailable"),
            ("radio_frequency.garage_transmitter", "rf-1", "Garage transmitter", "transmitter", used),
            ("radio_frequency.garage_receiver", "rf-1", "Garage receiver", "receiver", "unknown"),
        ]
        for proxy in proxies {
            hass.states[proxy.id] = DashboardEntityState(
                entityId: proxy.id,
                state: proxy.state,
                attributes: ["device_class": .string(proxy.deviceClass), "friendly_name": .string(proxy.name)]
            )
            hass.entities[proxy.id] = DashboardEntityRegistryEntry(
                entityId: proxy.id,
                deviceId: proxy.device,
                platform: "esphome",
                name: proxy.name
            )
        }
        hass.devices["ir-1"] = DashboardDevice(id: "ir-1", name: "Living room IR proxy")
        hass.devices["rf-1"] = DashboardDevice(id: "rf-1", name: "Garage RF bridge")
        return hass
    }()

    /// A context over this home, in UTC. Taps go nowhere.
    static let context: DashboardContext = {
        let context = DashboardContext(
            hass: hass,
            states: DashboardStateStore(entities: DashboardConfigPreviewFixtures.states),
            describer: DashboardPreviewFixtures.describer,
            wording: DashboardWording(
                userData: ["language": "en", "time_zone": "server"],
                translations: DashboardConfigPreviewFixtures.translations,
                timeZone: DashboardPanelsPreviewFixtures.timeZone
            )
        )
        context.connectRenderer()
        return context
    }()

    /// A preview host over this home.
    static func host() -> DashboardPanelsPreviewHost {
        let host = DashboardPanelsPreviewHost(context: context)
        host.flowWords = translations
        return host
    }
}
