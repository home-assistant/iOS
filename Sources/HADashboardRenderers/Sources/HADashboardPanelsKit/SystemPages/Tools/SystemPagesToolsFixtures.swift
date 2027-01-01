import Foundation
import HADashboardUIKit

/// What a server answers the developer tools and the discovery browsers of this folder with, in
/// previews, tests and the demo app: an invented network with a few devices, in the shapes a
/// Home Assistant 2026.12 server sends.
public enum SystemPagesToolsFixtures {
    /// The answers ``DashboardSystemPagesPreviewHost`` starts with.
    public static var preview: SystemPagesPreviewAnswers {
        SystemPagesPreviewAnswers(
            answers: [
                SystemPagesServerRequest.eventListeners.call.key: eventListeners,
                SystemPagesServerRequest.statisticIds.call.key: .array(statisticIds),
                SystemPagesServerRequest.validateStatistics.call.key: statisticIssues,
                "recorder/statistics_during_period": ["kitchen_sink:energy_consumption_kwh": .array(statisticValues)],
            ],
            subscriptionMessages: [
                SystemPagesSubscription.dhcpDiscovery.call.key: [["add": .array(dhcpDevices)]],
                SystemPagesSubscription.ssdpDiscovery.call.key: [["add": .array(ssdpDevices)]],
                SystemPagesSubscription.zeroconfDiscovery.call.key: [
                    ["add": .array(Array(zeroconfServices.prefix(2)))],
                    ["add": .array(Array(zeroconfServices.dropFirst(2)))],
                ],
            ]
        )
    }

    /// The moment the fixtures are of, which a preview sets as
    /// ``EnvironmentValues/dashboardPanelNow``: 2026-12-21 at 11:00 UTC.
    public static let now = Date(timeIntervalSince1970: 1_797_850_800)

    // MARK: Events

    /// `GET /api/events`
    public static let eventListeners: HADashboardValue = [
        ["event": "state_changed", "listener_count": 6],
        ["event": "homeassistant_stop", "listener_count": 24],
        ["event": "call_service", "listener_count": 1],
        ["event": "automation_reloaded", "listener_count": 2],
    ]

    // MARK: Statistics

    private static func statistic(
        _ id: String,
        unit: String,
        source: String = "recorder",
        name: HADashboardValue = .null,
        hasSum: Bool = false,
        unitClass: HADashboardValue = .null
    ) -> HADashboardValue {
        [
            "statistic_id": .string(id),
            "display_unit_of_measurement": .string(unit),
            "has_mean": .bool(!hasSum),
            "mean_type": hasSum ? 0 : 1,
            "has_sum": .bool(hasSum),
            "name": name,
            "source": .string(source),
            "statistics_unit_of_measurement": .string(unit),
            "unit_class": unitClass,
        ]
    }

    /// `recorder/list_statistic_ids`
    public static let statisticIds: [HADashboardValue] = [
        statistic("sensor.living_room_temperature", unit: "°C", unitClass: "temperature"),
        statistic("sensor.living_room_humidity", unit: "%"),
        statistic("sensor.coffee_machine_energy", unit: "kWh", hasSum: true, unitClass: "energy"),
        statistic(
            "kitchen_sink:energy_consumption_kwh",
            unit: "kWh",
            source: "kitchen_sink",
            name: "Energy consumption 1",
            hasSum: true,
            unitClass: "energy"
        ),
        statistic(
            "kitchen_sink:temperature_outdoor",
            unit: "°C",
            source: "kitchen_sink",
            name: "Outdoor temperature",
            unitClass: "temperature"
        ),
        statistic("sensor.statistics_issues_issue_1", unit: "m³", unitClass: "volume"),
        statistic("sensor.statistics_issues_issue_3", unit: "m³", unitClass: "volume"),
        statistic("sensor.statistics_issues_issue_5", unit: "°"),
    ]

    /// `recorder/validate_statistics`
    public static let statisticIssues: HADashboardValue = [
        "sensor.statistics_issues_issue_1": [unitsChangedIssue("sensor.statistics_issues_issue_1")],
        "sensor.statistics_issues_issue_3": [
            ["type": "state_class_removed", "data": ["statistic_id": "sensor.statistics_issues_issue_3"]],
            unitsChangedIssue("sensor.statistics_issues_issue_3"),
        ],
        "sensor.statistics_issues_issue_5": [
            [
                "type": "mean_type_changed",
                "data": [
                    "statistic_id": "sensor.statistics_issues_issue_5",
                    "state_mean_type": 2,
                    "metadata_mean_type": 1,
                ],
            ],
        ],
        "sensor.removed_sensor": [["type": "no_state", "data": ["statistic_id": "sensor.removed_sensor"]]],
    ]

    private static func unitsChangedIssue(_ id: String) -> HADashboardValue {
        [
            "type": "units_changed",
            "data": [
                "statistic_id": .string(id),
                "state_unit": "W",
                "state_unit_class": "power",
                "metadata_unit": "m³",
                "metadata_unit_class": "volume",
                "supported_unit": "CCF, L, MCF, fl. oz., ft³, gal, mL, m³",
            ],
        ]
    }

    /// A statistic's periods in a `recorder/statistics_during_period` answer: five hours.
    public static let statisticValues: [HADashboardValue] = [
        statisticValue(1_797_832_800_000, sum: 52.502308170142086, change: 0.4703516997083881),
        statisticValue(1_797_836_400_000, sum: 52.57909048775461, change: 0.07678231761252619),
        statisticValue(1_797_840_000_000, sum: 53.30400837448103, change: 0.7249178867264163),
        statisticValue(1_797_843_600_000, sum: 53.90238538766151, change: 0.5983770131804818),
        statisticValue(1_797_847_200_000, sum: 54.7104739870279, change: 0.8080885993663927),
    ]

    private static func statisticValue(_ start: Double, sum: Double, change: Double) -> HADashboardValue {
        [
            "start": .number(start),
            "end": .number(start + 3_600_000),
            "state": .null,
            "sum": .number(sum),
            "last_reset": .null,
            "change": .number(change),
        ]
    }

    // MARK: Discovery

    /// `dhcp/subscribe_discovery`'s `add`.
    public static let dhcpDevices: [HADashboardValue] = [
        ["mac_address": "B8:27:EB:12:34:56", "hostname": "octopi", "ip_address": "192.168.1.42"],
        ["mac_address": "00:17:88:AB:CD:EF", "hostname": "philips-hue", "ip_address": "192.168.1.20"],
        ["mac_address": "A4:CF:12:9A:00:11", "hostname": "shelly1pm-kitchen", "ip_address": "192.168.1.63"],
        ["mac_address": "DC:A6:32:01:02:03", "hostname": "living-room-tv", "ip_address": "192.168.1.77"],
    ]

    /// `ssdp/subscribe_discovery`'s `add`.
    public static let ssdpDevices: [HADashboardValue] = [
        [
            "name": "Living room TV",
            "ssdp_usn": "uuid:5f9ec1b3-ed59-1900-4530-00a0deadbeef::urn:schemas-upnp-org:device:MediaRenderer:1",
            "ssdp_st": "urn:schemas-upnp-org:device:MediaRenderer:1",
            "ssdp_location": "http://192.168.1.77:9197/dmr",
            "ssdp_nt": .null,
            "ssdp_udn": "uuid:5f9ec1b3-ed59-1900-4530-00a0deadbeef",
            "ssdp_ext": "",
            "ssdp_server": "Linux/5.4 UPnP/1.0 DLNADOC/1.50",
            "ssdp_headers": [
                "CACHE-CONTROL": "max-age=1800",
                "LOCATION": "http://192.168.1.77:9197/dmr",
                "SERVER": "Linux/5.4 UPnP/1.0 DLNADOC/1.50",
                "ST": "urn:schemas-upnp-org:device:MediaRenderer:1",
            ],
            "ssdp_all_locations": ["http://192.168.1.77:9197/dmr"],
            "upnp": [
                "deviceType": "urn:schemas-upnp-org:device:MediaRenderer:1",
                "friendlyName": "Living room TV",
                "manufacturer": "Example Electronics",
                "modelName": "QE55",
                "UDN": "uuid:5f9ec1b3-ed59-1900-4530-00a0deadbeef",
                "serviceList": [
                    "service": [
                        "serviceType": "urn:schemas-upnp-org:service:AVTransport:1",
                        "serviceId": "urn:upnp-org:serviceId:AVTransport",
                        "controlURL": "/upnp/control/AVTransport1",
                    ],
                ],
            ],
            "x_homeassistant_matching_domains": ["dlna_dmr"],
        ],
        [
            "name": "Hue Bridge (192.168.1.20)",
            "ssdp_usn": "uuid:2f402f80-da50-11e1-9b23-001788abcdef::upnp:rootdevice",
            "ssdp_st": "upnp:rootdevice",
            "ssdp_location": "http://192.168.1.20:80/description.xml",
            "ssdp_headers": [
                "LOCATION": "http://192.168.1.20:80/description.xml",
                "SERVER": "Hue/1.0 UPnP/1.0 IpBridge/1.60.0",
                "ST": "upnp:rootdevice",
                "hue-bridgeid": "001788FFFEABCDEF",
            ],
            "ssdp_all_locations": ["http://192.168.1.20:80/description.xml"],
            "upnp": [
                "deviceType": "urn:schemas-upnp-org:device:Basic:1",
                "friendlyName": "Hue Bridge (192.168.1.20)",
                "manufacturer": "Signify",
                "modelName": "Philips hue bridge 2015",
                "modelNumber": "BSB002",
            ],
            "x_homeassistant_matching_domains": ["hue"],
        ],
        [
            "name": .null,
            "ssdp_usn": "uuid:9ab0c000-f668-11de-9976-000000000001::urn:dial-multiscreen-org:service:dial:1",
            "ssdp_st": "urn:dial-multiscreen-org:service:dial:1",
            "ssdp_location": .null,
            "ssdp_headers": ["ST": "urn:dial-multiscreen-org:service:dial:1"],
            "ssdp_all_locations": [],
            "upnp": [:],
            "x_homeassistant_matching_domains": [],
        ],
    ]

    /// `zeroconf/subscribe_discovery`'s `add`, over two messages.
    public static let zeroconfServices: [HADashboardValue] = [
        [
            "name": "Kitchen speaker._airplay._tcp.local.",
            "type": "_airplay._tcp.local.",
            "port": 7000,
            "properties": [
                "deviceid": "AA:BB:CC:11:22:33",
                "model": "AudioAccessory5,1",
                "features": "0x4A7FCA00,0x3C356BD0",
                "srcvers": "770.8.1",
            ],
            "ip_addresses": ["192.168.1.31", "fe80::1c2d:3e4f:5a6b:7c8d"],
        ],
        [
            "name": "Printer._ipp._tcp.local.",
            "type": "_ipp._tcp.local.",
            "port": 631,
            "properties": ["rp": "ipp/print", "ty": "Example LaserJet", "pdl": "application/pdf,image/urf"],
            "ip_addresses": ["192.168.1.90"],
        ],
        [
            "name": "Home._home-assistant._tcp.local.",
            "type": "_home-assistant._tcp.local.",
            "port": 8123,
            "properties": [
                "location_name": "Home",
                "version": "2026.12.3",
                "internal_url": "http://homeassistant.local:8123",
                "requires_api_password": true,
            ],
            "ip_addresses": ["192.168.1.2"],
        ],
        [
            "name": "shelly1pm-kitchen._http._tcp.local.",
            "type": "_http._tcp.local.",
            "port": 80,
            "properties": ["gen": "2", "app": "Plus1PM", "ver": "1.4.4"],
            "ip_addresses": ["192.168.1.63"],
        ],
    ]
}
