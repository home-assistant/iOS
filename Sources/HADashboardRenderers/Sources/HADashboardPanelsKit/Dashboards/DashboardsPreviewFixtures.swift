import Foundation
import HADashboardUIKit

/// What ``DashboardsPreviewServer`` starts with, in the shapes a server sends them (captured from
/// Home Assistant 2026.12 and cut down).
enum DashboardsPreviewFixtures {
    static let dashboards: [HADashboardValue] = [
        [
            "id": "rooms", "url_path": "lovelace-rooms", "title": "Rooms", "icon": "mdi:floor-plan",
            "mode": "storage", "require_admin": false, "show_in_sidebar": true,
        ],
        [
            "id": "wall_tablet", "url_path": "wall-tablet", "title": "Wall tablet", "icon": "mdi:tablet",
            "mode": "yaml", "filename": "wall.yaml", "require_admin": true, "show_in_sidebar": false,
        ],
        [
            "id": "map", "url_path": "map", "title": "Map", "icon": "mdi:map", "mode": "storage",
            "require_admin": false, "show_in_sidebar": true,
        ],
    ]

    static let panels: [String: HADashboardValue] = [
        "home": panel("home", component: "home", icon: "mdi:home", title: "home"),
        "light": panel("light", component: "light", icon: "mdi:lamps", title: "light"),
        "security": panel("security", component: "security", icon: "mdi:security", title: "security"),
        "climate": panel("climate", component: "climate", icon: "mdi:home-thermometer", title: "climate"),
        "energy": panel("energy", component: "energy", icon: "mdi:lightning-bolt", title: "energy"),
        "maintenance": panel(
            "maintenance",
            component: "maintenance",
            icon: "mdi:wrench",
            title: "maintenance",
            isVisibleByDefault: false
        ),
        "lovelace-rooms": panel("lovelace-rooms", component: "lovelace", icon: "mdi:floor-plan", title: "Rooms"),
        "map": panel("map", component: "lovelace", icon: "mdi:map", title: "Map"),
        "logbook": panel("logbook", component: "logbook", icon: "mdi:format-list-bulleted-type", title: "logbook"),
        "history": panel("history", component: "history", icon: "mdi:chart-box", title: "history"),
        "todo": panel("todo", component: "todo", icon: "mdi:clipboard-list", title: "todo"),
        "config": panel("config", component: "config", icon: "mdi:cog", title: "config", requiresAdmin: true),
        "profile": panel("profile", component: "profile", icon: nil, title: nil),
    ]

    static let resources: [HADashboardValue] = [
        ["id": "a1", "type": "module", "url": "/hacsfiles/mini-graph-card/mini-graph-card-bundle.js"],
        ["id": "b2", "type": "css", "url": "/local/fonts.css"],
        ["id": "c3", "type": "js", "url": "/local/legacy-card.js"],
    ]

    /// As Home Assistant 2026.12 answers `energy/get_prefs`, with a fixed cost as newer servers keep
    /// them. The `null`s are written out as the server sends them.
    static let energyPreferences: [String: HADashboardValue] = [
        "energy_sources": [
            .object([
                "type": "grid", "name": "Grid", "stat_energy_from": "nativedemo:grid_import",
                "stat_energy_to": "nativedemo:grid_export", "stat_cost": "nativedemo:grid_import_cost",
                "stat_compensation": .null, "entity_energy_price": .null, "number_energy_price": .null,
                "entity_energy_price_export": .null, "number_energy_price_export": 0.08,
                "stat_rate": "sensor.grid_power",
            ]),
            .object([
                "type": "solar", "name": "Roof panels", "stat_energy_from": "nativedemo:solar_production",
                "stat_rate": "sensor.solar_power", "config_entry_solar_forecast": .null,
            ]),
            [
                "type": "battery", "name": "Home battery", "stat_energy_from": "nativedemo:battery_discharge",
                "stat_energy_to": "nativedemo:battery_charge", "stat_soc": "sensor.home_battery_charge",
                "capacity": 10.0,
            ],
            .object([
                "type": "gas", "stat_energy_from": "nativedemo:gas_consumption", "stat_cost": .null,
                "entity_energy_price": .null, "number_energy_price": 1.2,
            ]),
            .object([
                "type": "water", "name": "Water", "stat_energy_from": "nativedemo:water_consumption",
                "stat_cost": "nativedemo:water_cost", "entity_energy_price": .null, "number_energy_price": .null,
            ]),
        ],
        "device_consumption": [
            ["stat_consumption": "nativedemo:fridge_energy", "name": "Fridge", "stat_rate": "sensor.fridge_power"],
            ["stat_consumption": "nativedemo:kitchen_energy", "name": "Kitchen"],
            [
                "stat_consumption": "nativedemo:oven_energy", "name": "Oven",
                "included_in_stat": "nativedemo:kitchen_energy",
            ],
        ],
        "device_consumption_water": [["stat_consumption": "nativedemo:shower_water", "name": "Shower"]],
        "device_consumption_gas": [],
        "fixed_costs": [
            .object([
                "id": "standing", "type": "grid", "name": "Standing charge", "number_amount": 0.45,
                "entity_amount": .null, "period": "day",
            ]),
        ],
    ]

    /// One list of issues an item, in each list's order: the gas source's price entity is missing.
    static let energyValidation: HADashboardValue = [
        "energy_sources": [
            [], [], [],
            [[
                "type": "entity_unavailable",
                "affected_entities": [["sensor.gas_price", "unavailable"]],
                "translation_placeholders": .null,
            ]],
            [],
        ],
        "device_consumption": [[], [], []],
        "device_consumption_water": [[]],
        "device_consumption_gas": [],
    ]

    static let statisticIds: HADashboardValue = .array([
        statistic("nativedemo:grid_import", "Grid import", "kWh", "energy"),
        statistic("nativedemo:grid_export", "Grid export", "kWh", "energy"),
        statistic("nativedemo:grid_import_cost", "Grid import cost", "EUR", nil),
        statistic("nativedemo:solar_production", "Solar production", "kWh", "energy"),
        statistic("nativedemo:battery_charge", "Battery charge", "kWh", "energy"),
        statistic("nativedemo:battery_discharge", "Battery discharge", "kWh", "energy"),
        statistic("nativedemo:gas_consumption", "Gas consumption", "m³", "volume"),
        statistic("nativedemo:water_consumption", "Water consumption", "L", "volume"),
        statistic("nativedemo:water_cost", "Water cost", "EUR", nil),
        statistic("nativedemo:fridge_energy", "Fridge energy", "kWh", "energy"),
        statistic("nativedemo:kitchen_energy", "Kitchen energy", "kWh", "energy"),
        statistic("nativedemo:oven_energy", "Oven energy", "kWh", "energy"),
        statistic("nativedemo:shower_water", "Shower water", "L", "volume"),
        statistic("sensor.grid_power", nil, "W", "power"),
        statistic("sensor.solar_power", nil, "W", "power"),
        statistic("sensor.fridge_power", nil, "W", "power"),
        statistic("sensor.gas_flow", nil, "m³/h", "volume_flow_rate"),
    ])

    private static func statistic(_ id: String, _ name: String?, _ unit: String, _ unitClass: String?)
        -> HADashboardValue {
        [
            "statistic_id": .string(id),
            "display_unit_of_measurement": .string(unit),
            "has_mean": .bool(unitClass == "power"),
            "has_sum": .bool(unitClass != "power"),
            "name": name.map(HADashboardValue.string) ?? .null,
            "source": .string(id.contains(":") ? "nativedemo" : "recorder"),
            "statistics_unit_of_measurement": .string(unit),
            "unit_class": unitClass.map(HADashboardValue.string) ?? .null,
        ]
    }

    /// The code the fixture's authenticator set-up accepts.
    static let mfaCode = "123456"

    /// The first step of setting up the authenticator app module, as `auth/setup_mfa` answers.
    static func mfaSetupForm(errors: [String: HADashboardValue]) -> HADashboardValue {
        [
            "type": "form",
            "flow_id": "mfa1",
            "handler": "totp",
            "step_id": "init",
            "data_schema": [["type": "string", "name": "code", "required": true]],
            "errors": .object(errors),
            "description_placeholders": [
                "code": "JBSWY3DPEHPK3PXP",
                "url": "otpauth://totp/Home%20Assistant:paulus?secret=JBSWY3DPEHPK3PXP&issuer=Home%20Assistant",
                "qr_code": "<svg></svg>",
            ],
            "last_step": .null,
        ]
    }

    /// The server's words for the authenticator app's set-up (`auth/strings.json`, `mfa_setup`).
    static let mfaTranslations: [String: String] = [
        "component.auth.mfa_setup.totp.step.init.title": "Set up two-factor authentication using TOTP",
        "component.auth.mfa_setup.totp.step.init.description":
            "To activate two-factor authentication using time-based one-time passwords, scan the QR code with "
            + "your authentication app.\n\n{qr_code}\n\nAfter scanning the code, enter the six-digit code from "
            + "your app to verify the setup. If you have problems scanning the QR code, do a manual setup with "
            + "code **`{code}`**.",
        "component.auth.mfa_setup.totp.step.init.data.code": "Code",
        "component.auth.mfa_setup.totp.error.invalid_code": "Invalid code, please try again.",
    ]

    private static func panel(
        _ urlPath: String,
        component: String,
        icon: String?,
        title: String?,
        requiresAdmin: Bool = false,
        isVisibleByDefault: Bool = true
    ) -> HADashboardValue {
        [
            "component_name": .string(component),
            "icon": icon.map(HADashboardValue.string) ?? .null,
            "title": title.map(HADashboardValue.string) ?? .null,
            "default_visible": .bool(isVisibleByDefault),
            "config": .null,
            "url_path": .string(urlPath),
            "require_admin": .bool(requiresAdmin),
            "config_panel_domain": .null,
            "show_in_sidebar": true,
        ]
    }
}
