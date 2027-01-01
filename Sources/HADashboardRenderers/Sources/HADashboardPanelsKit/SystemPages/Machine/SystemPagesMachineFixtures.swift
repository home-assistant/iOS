import Foundation
import HADashboardUIKit

/// What a server answers the machine's pages with (network, hardware, storage), in previews,
/// tests and the demo app: a Home Assistant Yellow on Home Assistant OS with a wired and a
/// wireless interface, reached at a local address, its HTTP server on the default port.
public enum SystemPagesMachineFixtures {
    /// The answers ``DashboardSystemPagesPreviewHost`` starts with: only what these pages alone
    /// ask. What other pages ask too (`get_config`, the Supervisor's host) is set by ``host(supervisor:)``.
    public static var preview: SystemPagesPreviewAnswers {
        SystemPagesPreviewAnswers(
            answers: [
                "network": networkAdapters,
                "network/url": networkURLs,
                "http/config": httpConfig,
                "supervisor/api GET /network/info": supervisorNetwork,
                "supervisor/api GET /network/interface/wlan0/accesspoints": accessPoints,
                "supervisor/api GET /mounts": SystemPagesHardwareFixtures.mounts,
                "supervisor/api GET /os/datadisk/list": SystemPagesHardwareFixtures.dataDisks,
                "hardware/info": SystemPagesHardwareFixtures.hardware,
                "supervisor/api GET /os/info": SystemPagesHardwareFixtures.operatingSystem,
                "supervisor/api GET /hardware/info": SystemPagesHardwareFixtures.supervisorHardware,
            ],
            subscriptionMessages: ["hardware/subscribe_system_status": SystemPagesHardwareFixtures.systemStatus]
        )
    }

    /// A preview host that answers everything the machine's pages ask.
    /// - Parameter supervisor: Whether the server runs a Supervisor (Home Assistant OS), which
    ///   the host's name, the interfaces, the storage and most of the hardware need.
    @MainActor
    public static func host(supervisor: Bool = true) -> DashboardSystemPagesPreviewHost {
        let panels = DashboardPanelsPreviewHost(context: context(supervisor: supervisor))
        panels.systemServer.hasSupervisor = supervisor
        let host = DashboardSystemPagesPreviewHost(panels: panels)
        host.answers["get_config"] = configuration(supervisor: supervisor)
        host.answers["cloud/status"] = ["logged_in": false, "cloud": "disconnected", "http_use_ssl": false]
        if supervisor {
            host.answers["supervisor/api GET /host/info"] = hostInfo
        } else {
            for key in host.answers.keys where key.hasPrefix("supervisor/api") {
                host.answers[key] = nil
            }
        }
        return host
    }

    /// The home of the settings' previews on this server: with the integrations it says it has.
    @MainActor
    private static func context(supervisor: Bool) -> DashboardContext {
        var hass = DashboardConfigPreviewFixtures.hass
        hass.components.formUnion(components(supervisor: supervisor))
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
    }

    /// The integrations the machine's pages look for.
    private static func components(supervisor: Bool) -> [String] {
        [
            "backup", "recorder", "hardware", "cloud", "network", "system_log", "dhcp", "ssdp", "zeroconf", "usb",
            "http",
        ] + (supervisor ? ["hassio"] : [])
    }

    /// `get_config`, with the integrations the machine's pages look for.
    public static func configuration(supervisor: Bool) -> HADashboardValue {
        [
            "location_name": "Home",
            "version": "2026.12.3",
            "external_url": .null,
            "internal_url": .null,
            "config_source": "storage",
            "components": HADashboardValue(components(supervisor: supervisor)),
        ]
    }

    /// `/host/info` of the Supervisor.
    public static let hostInfo: HADashboardValue = [
        "hostname": "homeassistant",
        "operating_system": "Home Assistant OS 16.3",
        "kernel": "6.12.48-haos",
        "chassis": "embedded",
        "disk_total": 116.7,
        "disk_used": 31.4,
        "disk_free": 80.6,
        "disk_life_time": 12,
        "features": ["reboot", "shutdown", "hostname", "network", "disk", "mount"],
    ]

    /// `network`: the adapters, the wired one detected and the default.
    public static let networkAdapters: HADashboardValue = [
        "adapters": [
            [
                "name": "end0",
                "index": 2,
                "enabled": true,
                "auto": true,
                "default": true,
                "ipv4": [["address": "192.0.2.10", "network_prefix": 24]],
                "ipv6": [["address": "fe80::1c2:3ff:fe04:506", "flowinfo": 0, "scope_id": 2, "network_prefix": 64]],
            ],
            [
                "name": "wlan0",
                "index": 3,
                "enabled": false,
                "auto": false,
                "default": false,
                "ipv4": [["address": "192.0.2.11", "network_prefix": 24]],
                "ipv6": [],
            ],
            [
                "name": "docker0",
                "index": 4,
                "enabled": false,
                "auto": false,
                "default": false,
                "ipv4": [["address": "172.30.232.1", "network_prefix": 23]],
                "ipv6": [],
            ],
        ],
        "configured_adapters": [],
    ]

    /// `network/url`.
    public static let networkURLs: HADashboardValue = [
        "internal": "http://192.0.2.10:8123",
        "external": .null,
        "cloud": .null,
    ]

    /// `http/config`: the kept settings, none on trial.
    public static let httpConfig: HADashboardValue = [
        "stable": [
            "server_port": 8123,
            "cors_allowed_origins": ["https://cast.home-assistant.io"],
            "login_attempts_threshold": -1,
            "ip_ban_enabled": true,
            "ssl_profile": "modern_v6",
            "use_x_frame_options": true,
            "created_at": "2026-12-20T19:04:29.250236+00:00",
            "error": .null,
            "error_message": .null,
            "ssl_peer_certificate_remote": false,
        ],
        "pending": .null,
        "revert_at": .null,
        "active_config_type": "stable",
        "default": [
            "server_port": 8123,
            "ssl_peer_certificate_remote": false,
            "cors_allowed_origins": ["https://cast.home-assistant.io"],
            "login_attempts_threshold": -1,
            "ip_ban_enabled": true,
            "ssl_profile": "intermediate_v6",
            "use_x_frame_options": true,
        ],
    ]

    /// The HTTP server on trial after its port and its ban settings were changed, to be reverted
    /// four and a half minutes after the fixtures' moment.
    @MainActor
    public static var httpOnTrial: HTTPConfigState {
        var state = HTTPConfigState(value: httpConfig) ?? HTTPConfigState(stable: [:])
        var pending = state.stable
        pending["server_port"] = 8443
        pending["ip_ban_enabled"] = false
        pending["trusted_proxies"] = ["192.0.2.0/24"]
        state.pending = pending
        state.revertAt = DashboardSystemPreviewServer.now.addingTimeInterval(270)
        state.activeConfigType = .pending
        return state
    }

    /// `/network/info` of the Supervisor: a wired interface with a static address and a wireless
    /// one on a network.
    public static let supervisorNetwork: HADashboardValue = [
        "interfaces": [
            [
                "interface": "end0",
                "type": "ethernet",
                "enabled": true,
                "connected": true,
                "primary": true,
                "mac": "02:C2:03:04:05:06",
                "ipv4": [
                    "method": "static",
                    "address": ["192.0.2.10/24"],
                    "gateway": "192.0.2.1",
                    "nameservers": ["1.1.1.1", "192.0.2.1"],
                    "ready": true,
                ],
                "ipv6": [
                    "method": "auto",
                    "address": ["fe80::1c2:3ff:fe04:506/64"],
                    "gateway": .null,
                    "nameservers": [],
                    "ready": true,
                ],
                "wifi": .null,
            ],
            [
                "interface": "wlan0",
                "type": "wireless",
                "enabled": true,
                "connected": true,
                "primary": false,
                "mac": "02:C2:03:04:05:07",
                "ipv4": [
                    "method": "auto",
                    "address": ["192.0.2.11/24"],
                    "gateway": "192.0.2.1",
                    "nameservers": ["192.0.2.1"],
                    "ready": true,
                ],
                "ipv6": ["method": "disabled", "address": [], "gateway": .null, "nameservers": [], "ready": false],
                "wifi": ["mode": "infrastructure", "auth": "wpa-psk", "ssid": "Home", "signal": 71],
            ],
        ],
        "docker": ["interface": "hassio", "address": "172.30.32.0/23", "gateway": "172.30.32.1", "dns": "172.30.32.3"],
        "host_internet": true,
        "supervisor_internet": true,
    ]

    /// What the wireless interface sees, one network twice.
    public static let accessPoints: HADashboardValue = [
        "accesspoints": [
            ["mode": "infrastructure", "ssid": "Home", "mac": "0A:00:27:00:00:01", "frequency": 5180, "signal": 71],
            ["mode": "infrastructure", "ssid": "Home", "mac": "0A:00:27:00:00:02", "frequency": 2437, "signal": 55],
            ["mode": "infrastructure", "ssid": "Guests", "mac": "0A:00:27:00:00:03", "frequency": 2437, "signal": 48],
            ["mode": "infrastructure", "ssid": "", "mac": "0A:00:27:00:00:04", "frequency": 2462, "signal": 30],
        ],
    ]
}
