import Foundation
import HADashboardUIKit

/// A stand-in for a server with the Supervisor, for previews and tests: a few apps written from
/// the frontend's types (`HassioAddonInfo`, `HassioAddonDetails`, `HassioStats`), the requests it
/// was sent, and what they change.
@MainActor
public final class DashboardAppsPreviewServer {
    /// Every request the pages sent, in order.
    public private(set) var requests: [AppsServerRequest] = []
    /// The installed apps' info, by slug.
    public var apps: [String: HADashboardValue] = DashboardAppsPreviewServer.installed
    /// The device registry's list: the devices the Supervisor's integration registers for its apps.
    public var devices: HADashboardValue = DashboardAppsPreviewFixtures.devices
    /// The Supervisor's jobs.
    public var jobs: HADashboardValue = ["jobs": []]
    /// The store's repositories.
    public var repositories: HADashboardValue = DashboardAppsPreviewServer.repositories
    /// The container registries' logins, as the server answers them: without their passwords.
    public var registries: HADashboardValue = DashboardAppsPreviewServer.registries
    /// An app that is known once a repository was added.
    public var appOfAddedRepository: (slug: String, info: HADashboardValue)?
    /// What the Supervisor's events' subscription sends, before it ends.
    public var events: [HADashboardValue] = []
    /// A request the server refuses, with what it says.
    public var failure: (request: AppsServerRequest, message: String)?
    /// Whether the saved options of an app are valid.
    public var optionsValidation: HADashboardValue = ["message": "", "valid": true, "pwned": .null]

    public init() {}

    public func answer(_ request: AppsServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
        requests.append(request)
        if let failure, failure.request == request {
            return .failure(DashboardPanelError(message: failure.message))
        }
        switch request {
        case .apps:
            let list = apps.keys.sorted().compactMap { apps[$0] }.map { app in
                HADashboardValue.object((app.objectValue ?? [:]).filter { Self.listFields.contains($0.key) })
            }
            return .success(["addons": .array(list)])
        case .jobs:
            return .success(jobs)
        case .reloadStore:
            return .success(.null)
        case .store:
            return .success(store)
        case .repositories:
            return .success(repositories)
        case let .addRepository(url):
            repositories = .array((repositories.arrayValue ?? []) + [
                ["slug": "added", "name": .string(url), "maintainer": "", "source": .string(url), "url": .string(url)],
            ])
            if let added = appOfAddedRepository {
                apps[added.slug] = added.info
            }
        case let .removeRepository(slug):
            repositories = .array((repositories.arrayValue ?? []).filter { $0["slug"]?.stringValue != slug })
        case .registries:
            return .success(registries)
        case let .addRegistry(login):
            changeRegistries { $0[login.host] = ["username": .string(login.username)] }
        case let .removeRegistry(host):
            changeRegistries { $0[host] = nil }
        case let .install(slug):
            // An installed app has a version, and starts stopped.
            if let app = Self.available[slug] {
                apps[slug] = app.merging(["version": app["version_latest"] ?? "1.0.0", "state": "stopped"])
            }
        case let .app(slug):
            return (apps[slug] ?? Self.available[slug]).map { .success($0) }
                ?? .failure(DashboardPanelError(message: "App \(slug) does not exist"))
        case .stats:
            return .success(Self.stats)
        case .changelog:
            return .success(.string(Self.changelog))
        case .documentation:
            return .success(.string(Self.documentation))
        case .validateOptions:
            return .success(optionsValidation)
        case .audioHardware:
            return .success(Self.audioHardware)
        case let .setOptions(slug, options):
            change(slug, ["options": options ?? Self.defaultOptions])
        case let .setNetwork(slug, ports):
            change(slug, ["network": ports.map { ports in
                .object(ports.mapValues { $0.map { .number(Double($0)) } ?? .null })
            } ?? Self.defaultNetwork])
        case let .setAudio(slug, input, output):
            change(slug, [
                "audio_input": input.map(HADashboardValue.string) ?? .null,
                "audio_output": output.map(HADashboardValue.string) ?? .null,
            ])
        case let .start(slug):
            change(slug, ["state": "started"])
        case let .stop(slug):
            change(slug, ["state": "stopped"])
        case .restart, .rebuild:
            break
        case let .uninstall(slug, _):
            apps[slug] = nil
        case let .setOption(slug, option):
            change(slug, option.data.objectValue ?? [:])
        case let .setProtected(slug, isProtected):
            change(slug, ["protected": .bool(isProtected)])
        }
        return .success(.null)
    }

    public func events(_ subscription: AppsServerSubscription) -> AsyncStream<HADashboardValue> {
        let events = events
        return AsyncStream { continuation in
            for event in events {
                continuation.yield(event)
            }
            // Then it ends, as a server does that closes the subscription: a page reads on from
            // what it has, and a test of what the events change comes to its end.
            continuation.finish()
        }
    }

    /// `SupervisorStore`: every app of the repositories, the installed ones marked, and the
    /// repositories.
    public var store: HADashboardValue {
        let installed = apps.values.map { app in
            HADashboardValue.object((app.objectValue ?? [:]).filter { Self.listFields.contains($0.key) })
                .merging(["installed": true])
        }
        let others = Self.available.filter { apps[$0.key] == nil }.values.map { app in
            HADashboardValue.object((app.objectValue ?? [:]).filter { Self.listFields.contains($0.key) })
                .merging(["installed": false])
        }
        let all = (installed + others).sorted { ($0["slug"]?.stringValue ?? "") < ($1["slug"]?.stringValue ?? "") }
        return .object(["addons": .array(all), "repositories": repositories])
    }

    private func change(_ slug: String, _ fields: [String: HADashboardValue]) {
        apps[slug] = apps[slug]?.merging(fields)
    }

    private func changeRegistries(_ change: (inout [String: HADashboardValue]) -> Void) {
        var logins = registries["registries"]?.objectValue ?? [:]
        change(&logins)
        registries = .object(["registries": .object(logins)])
    }

    /// An installed app of the fixtures.
    public static func app(_ slug: String) -> SupervisorApp {
        SupervisorApp(value: installed[slug] ?? [:])
    }

    /// The fields of `HassioAddonInfo`: what `/addons` lists of an app.
    static let listFields: Set<String> = [
        "advanced", "available", "build", "description", "detached", "homeassistant", "icon", "logo", "name",
        "repository", "slug", "stage", "state", "system_managed", "update_available", "url", "version_latest",
        "version",
    ]

    public static let stats: HADashboardValue = [
        "blk_read": 0, "blk_write": 0, "cpu_percent": 0.4, "cpu_system_usage": 0, "cpu_usage": 0,
        "memory_limit": 8_233_619_456, "memory_percent": 3.2, "memory_usage": 263_475_822, "network_rx": 0,
        "network_tx": 0, "online_cpus": 4,
    ]

    public static let documentation = """
    # Home Assistant App: Mosquitto broker

    ## Installation

    1. Open the app store and install the **Mosquitto broker** app.
    2. Start the app.

    ## Configuration

    Add a login for each client under `logins`, then restart the app.
    """

    /// `HassioHardwareAudioList`.
    public static let audioHardware: HADashboardValue = [
        "audio": [
            "input": ["alsa_input.usb-mic": "USB microphone"],
            "output": ["alsa_output.hdmi": "HDMI", "alsa_output.usb-speaker": "USB speaker"],
        ],
    ]

    /// What the fixture's broker is set to when its options are put back to their defaults.
    public static let defaultOptions: HADashboardValue = .object([
        "logins": .array([]), "require_certificate": false, "certfile": "fullchain.pem",
        "customize": .object(["active": false, "folder": "mosquitto"]),
    ])

    /// The fixture's broker's ports as its image sets them.
    public static let defaultNetwork: HADashboardValue = .object([
        "1883/tcp": 1883, "1884/tcp": 1884, "8883/tcp": 8883, "8884/tcp": .null,
    ])

    /// The Supervisor's description of the fixture's broker's options (`schema` of
    /// `HassioAddonDetails`), and its words for them.
    static let brokerConfiguration: [String: HADashboardValue] = [
        "options": .object([
            "logins": .array([]), "require_certificate": false, "certfile": "fullchain.pem",
            "customize": .object(["active": false, "folder": "mosquitto"]),
        ]),
        "schema": [
            ["name": "logins", "type": "schema", "multiple": true, "required": true, "schema": [
                ["name": "username", "type": "string", "required": true],
                ["name": "password", "type": "string", "required": true],
            ]],
            ["name": "require_certificate", "type": "boolean", "required": true],
            ["name": "certfile", "type": "string", "required": true],
            ["name": "cafile", "type": "string", "optional": true],
            ["name": "customize", "type": "schema", "required": true, "schema": [
                ["name": "active", "type": "boolean", "required": true],
                ["name": "folder", "type": "string", "required": true],
            ]],
            ["name": "debug", "type": "boolean", "optional": true],
        ],
        "translations": ["en": ["configuration": [
            "logins": ["name": "Logins", "description": "The users the broker lets in."],
            "require_certificate": ["name": "Require client certificate"],
            "certfile": ["name": "Certificate file"],
            "customize": ["name": "Customize", "fields": ["active": ["name": "Active"], "folder": ["name": "Folder"]]],
        ], "network": ["1883/tcp": "Normal MQTT", "8883/tcp": "Normal MQTT with SSL"]]],
        "network": .object(["1883/tcp": 1883, "1884/tcp": 1884, "8883/tcp": 8883, "8884/tcp": .null]),
        "network_description": ["1884/tcp": "MQTT over WebSocket", "8884/tcp": "MQTT over WebSocket with SSL"],
        "audio": true,
    ]

    public static let changelog = """
    # Changelog

    ## 6.5.2

    - Bump Mosquitto to 2.0.22
    - Fix the websocket listener on IPv6

    ## 6.5.1

    - Improve the health check

    ## 6.5.0

    - Add support for customising the listeners
    """

    private static func details(
        slug: String,
        name: String,
        description: String,
        _ fields: [String: HADashboardValue]
    ) -> HADashboardValue {
        let base: [String: HADashboardValue] = [
            "advanced": false, "apparmor": "default", "arch": ["aarch64", "amd64"], "audio": false,
            "audio_input": .null, "audio_output": .null, "auth_api": false, "auto_update": false, "available": true,
            "boot": "auto", "boot_config": "auto", "build": false, "changelog": true,
            "description": .string(description), "detached": false, "devices": [], "devicetree": false,
            "discovery": [], "dns": [], "docker_api": false, "documentation": true, "full_access": false,
            "gpio": false, "hassio_api": false, "hassio_role": "default", "homeassistant": .null,
            "homeassistant_api": false, "host_dbus": false, "host_ipc": false, "host_network": false,
            "host_pid": false, "host_uts": false, "hostname": .string(slug.replacingOccurrences(of: "_", with: "-")),
            "icon": true, "ingress": false, "ingress_entry": .null, "ingress_panel": false, "ingress_port": .null,
            "ingress_url": .null, "ip_address": "172.30.33.2", "kernel_modules": false, "logo": true,
            "long_description": .null, "machine": [], "name": .string(name), "network": .null,
            "network_description": .null, "options": [:], "privileged": [], "protected": true, "rating": 6,
            "repository": "core", "schema": [], "services": [], "signed": true, "slug": .string(slug),
            "stage": "stable", "startup": "services", "state": "started", "stdin": false,
            "system_managed": false, "system_managed_config_entry": .null, "translations": [:], "uart": false,
            "udev": false, "update_available": false, "url": "https://github.com/home-assistant/addons",
            "usb": false, "version": "1.0.0", "version_latest": "1.0.0", "video": false, "watchdog": true,
            "webui": .null,
        ]
        return .object(base.merging(fields) { _, new in new })
    }

    /// `HassioDockerRegistries`.
    public static let registries: HADashboardValue = [
        "registries": [
            "ghcr.io": ["username": "someone"],
            "registry.example.com:5000": ["username": "home"],
        ],
    ]

    /// `StoreRepository`, as `/store` lists them.
    public static let repositories: HADashboardValue = [
        [
            "slug": "a0d7b954", "name": "Home Assistant Community Apps", "maintainer": "Franck Nijhof",
            "source": "https://github.com/hassio-addons/repository", "url": "https://addons.community",
        ],
        [
            "slug": "core", "name": "Official apps", "maintainer": "Home Assistant",
            "source": "core", "url": "https://home-assistant.io/apps",
        ],
        [
            "slug": "local", "name": "Local apps", "maintainer": "you", "source": "local",
            "url": "https://home-assistant.io/hassio",
        ],
        [
            "slug": "empty", "name": "A repository with no apps", "maintainer": "",
            "source": "https://example.com/r", "url": "",
        ],
    ]

    /// The apps of the store that are not installed (`StoreAddonDetails`).
    public static let available: [String: HADashboardValue] = [
        "core_samba": details(
            slug: "core_samba",
            name: "Samba share",
            description: "Expose Home Assistant folders with SMB/CIFS",
            ["version": .null, "version_latest": "12.5.0", "state": "unknown", "host_network": true],
        ),
        "a0d7b954_grafana": details(
            slug: "a0d7b954_grafana",
            name: "Grafana",
            description: "The open platform for beautiful analytics and monitoring",
            [
                "version": .null, "version_latest": "11.0.1", "state": "unknown", "repository": "a0d7b954",
                "ingress": true, "available": false, "icon": false,
            ],
        ),
    ]

    public static let installed: [String: HADashboardValue] = [
        "core_mosquitto": details(
            slug: "core_mosquitto",
            name: "Mosquitto broker",
            description: "An Open Source MQTT broker",
            brokerConfiguration.merging([
                "version": "6.5.1", "version_latest": "6.5.2", "update_available": true, "auth_api": true,
                "long_description": """
                # Home Assistant App: Mosquitto broker

                MQTT broker for Home Assistant.

                - Connect your MQTT devices
                - Works with the MQTT integration
                """,
            ]) { _, new in new }
        ),
        "core_configurator": details(
            slug: "core_configurator",
            name: "File editor",
            description: "Simple browser-based file editor for Home Assistant",
            [
                "version": "5.8.0", "version_latest": "5.8.0", "ingress": true, "ingress_panel": true,
                "homeassistant_api": true, "state": "stopped", "boot": "manual",
                "ingress_entry": "/api/hassio_ingress/abc", "ingress_url": "/api/hassio_ingress/abc/",
            ]
        ),
        "a0d7b954_ssh": details(
            slug: "a0d7b954_ssh",
            name: "Advanced SSH & Web Terminal",
            description: "A supercharged SSH & Web Terminal access to your Home Assistant instance",
            [
                "version": "21.0.3", "version_latest": "21.0.3", "repository": "a0d7b954", "ingress": true,
                "hassio_api": true, "hassio_role": "manager", "docker_api": true, "host_network": true,
                "full_access": true, "host_pid": true, "protected": false, "rating": 2, "apparmor": "disable",
                "stage": "experimental", "homeassistant_api": true, "signed": false,
                "url": "https://github.com/hassio-addons/addon-ssh",
            ]
        ),
        "local_legacy": details(
            slug: "local_legacy",
            name: "Legacy bridge [deprecated]",
            description: "Bridges an old protocol",
            [
                "version": "0.3.0", "version_latest": "0.3.0", "repository": "local", "build": true,
                "stage": "deprecated", "state": "error", "icon": false, "logo": false, "changelog": false,
                "documentation": false, "rating": 4, "signed": false, "webui": "http://[HOST]:8099/",
                "startup": "once",
                // An option of a kind the form does not show: edited as text.
                "options": .object(["devices": .array([.string("/dev/ttyUSB0")]), "mode": "bridge"]),
                "schema": [
                    ["name": "devices", "type": "device", "multiple": true, "required": true],
                    ["name": "mode", "type": "string", "required": true],
                ],
            ]
        ),
    ]
}
