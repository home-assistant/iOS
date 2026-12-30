import Foundation
@testable import Shared
import Testing

/// What tells where the person is, what their network is and what they wrote is replaced in a log
/// by a word for what it was.
struct LogRedactionPersonalDataTests {
    @Test func aPositionSentToTheServerIsReplaced() {
        let line = #"Location update payload: ["gps": [52.359998, 4.885219], "gps_accuracy": 5.0, "#
            + #""raw_gps": [52.359998, 4.885219], "battery": 100]"#

        #expect(
            LogRedaction.scrub(line) ==
                #"Location update payload: ["gps": <coordinates>, "gps_accuracy": 5.0, "#
                + #""raw_gps": <coordinates>, "battery": 100]"#
        )
    }

    @Test func aPositionPrintedByCoreLocationIsReplaced() {
        let location = "got raw locations [<+52.35999800,+4.88521900> +/- 5.00m (speed -1.00 mps / course -1.00)]"
        let region = "CLCircularRegion (identifier:'abc/zone.gym', center:<-33.86880000,+151.20930000>, radius:100.00m)"

        #expect(
            LogRedaction.scrub(location) ==
                "got raw locations [<coordinates> +/- 5.00m (speed -1.00 mps / course -1.00)]"
        )
        #expect(
            LogRedaction.scrub(region) ==
                "CLCircularRegion (identifier:'abc/zone.gym', center:<coordinates>, radius:100.00m)"
        )
    }

    @Test func theHomesPositionInTheServersConfigurationIsReplaced() {
        let line = #"for get_config: ["latitude": 52.3731, "time_zone": "Europe/Amsterdam", "longitude": -4.8922]"#

        #expect(
            LogRedaction.scrub(line) ==
                #"for get_config: ["latitude": <latitude>, "time_zone": "Europe/Amsterdam", "longitude": <longitude>]"#
        )
    }

    @Test func aDeviceNameIsReplacedUpToItsClosingQuote() {
        let line = #"["device_name": "Alex Morgan iPhone", "os_version": "27.3"]"#
        let json = #"{"registered_device_name":"Alex \"M\" iPhone","sortOrder":0}"#
        let optional = #"sourceDeviceName: Optional("Alex Morgan iPhone"), sourceDeviceID: phone"#

        #expect(LogRedaction.scrub(line) == #"["device_name": "<device name>", "os_version": "27.3"]"#)
        #expect(LogRedaction.scrub(json) == #"{"registered_device_name":"<device name>","sortOrder":0}"#)
        #expect(
            LogRedaction.scrub(optional) ==
                #"sourceDeviceName: Optional("<device name>"), sourceDeviceID: phone"#
        )
    }

    @Test func theNetworksNameIsReplaced() {
        let line = #"["start_ssid": "Morgan Family", "ssid": HomeNet, "bssid": aa:bb:cc:dd:ee:ff]"#

        #expect(LogRedaction.scrub(line) == #"["start_ssid": "<SSID>", "ssid": <SSID>, "bssid": <BSSID>]"#)
    }

    @Test(arguments: [
        "latitude: nil, longitude: nil",
        #"{"internalSSIDs":[],"internalURL":null,"override_device_name":""}"#,
        #"["gps_accuracy": 5.0, "connectivity_ssid": 1, "device_name_set": true]"#,
    ])
    func aFieldWithoutAValueAndAFieldOfAnotherNameAreLeftAlone(line: String) {
        #expect(LogRedaction.scrub(line) == line)
    }

    @Test func aTokenInAPathsQueryIsReplaced() {
        let line = #"url = "http://ha.local:8123/api/camera_proxy/camera.door?token=abcdef123456&width=640";"#
        let signed = "GET /api/image/serve/1/512x512?authSig=eyJhbGciOi.J9"

        #expect(
            LogRedaction.scrub(line) ==
                #"url = "http://ha.local:8123/api/camera_proxy/camera.door?token=<redacted>&width=640";"#
        )
        #expect(LogRedaction.scrub(signed) == "GET /api/image/serve/1/512x512?authSig=<redacted>")
    }

    @Test func whatIsAskedOfAssistIsReplaced() {
        let line = #"WebSocket: Sending: {"end_stage":"intent","id":30,"input":{"text":"call doctor \"J\" now"},"#
            + #""pipeline":"01maacr7","start_stage":"intent","type":"assist_pipeline\/run"}"#

        #expect(
            LogRedaction.scrub(line) ==
                #"WebSocket: Sending: {"end_stage":"intent","id":30,"input":{"text":"<Assist request>"},"#
                + #""pipeline":"01maacr7","start_stage":"intent","type":"assist_pipeline\/run"}"#
        )
    }

    @Test func aScannedCodeIsReplaced() {
        let line = #"sending {"command":"bar_code\/scan_result","id":4,"payload":{"format":"qr","#
            + #""rawValue":"WIFI:S:Home;T:WPA;P:hunter2;;"},"type":"command"}"#

        #expect(
            LogRedaction.scrub(line) ==
                #"sending {"command":"bar_code\/scan_result","id":4,"payload":{"format":"qr","#
                + #""rawValue":"<barcode>"},"type":"command"}"#
        )
        #expect(
            LogRedaction.scrub("Received: result success HARequestIdentifier(rawValue: 28)")
                == "Received: result success HARequestIdentifier(rawValue: 28)"
        )
    }

    /// While a server is being added its address is not one the app knows to take out.
    @Test func theAddressAConnectionIsOpenedToIsReplaced() {
        let line = #"WebSocket: connecting using HAConnectionInfo(url: http://192.168.77.12:8123, userAgent: nil)"#
        let known = "WebSocket: connecting using HAConnectionInfo(url: https://<remote UI URL>, userAgent: nil)"

        #expect(
            LogRedaction.scrub(line) ==
                "WebSocket: connecting using HAConnectionInfo(url: http://<server URL>:8123, userAgent: nil)"
        )
        #expect(LogRedaction.scrub(known) == known)
    }

    @Test func personalFieldsAreReplacedInWhatIsSentAndAnswered() throws {
        let value: [String: Any] = [
            "gps": [52.359998, 4.885219],
            "latitude": 52.3731,
            "device_name": "Alex Morgan iPhone",
            "internalSSIDs": ["Morgan Family", "Morgan Guests"],
            "internalHardwareAddresses": [String](),
            "override_device_name": "",
            "externalURL": NSNull(),
            "battery": 100,
        ]

        let redacted = try #require(LogRedaction.scrubValues(in: value) as? [String: Any])

        #expect(redacted["gps"] as? String == "<coordinates>")
        #expect(redacted["latitude"] as? String == "<latitude>")
        #expect(redacted["device_name"] as? String == "<device name>")
        // A list keeps its length, and what is empty stays so.
        #expect(redacted["internalSSIDs"] as? [String] == ["<SSID>", "<SSID>"])
        #expect(redacted["internalHardwareAddresses"] as? [String] == [])
        #expect(redacted["override_device_name"] as? String == "")
        #expect(redacted["externalURL"] is NSNull)
        #expect(redacted["battery"] as? Int == 100)
    }

    @Test func theTextOfANotificationIsReplaced() throws {
        let userInfo: [AnyHashable: Any] = [
            "aps": ["alert": ["title": "Front door", "body": "Alex unlocked the door"], "category": "ALARM"],
            "url": "/lovelace/security",
            1: ["alert": "Alex is home"],
        ]

        let redacted = try #require(LogRedaction.scrubValues(in: userInfo) as? [AnyHashable: Any])
        let aps = try #require(redacted["aps"] as? [String: Any])
        let other = try #require(redacted[1] as? [String: Any])

        #expect(aps["alert"] as? [String: String] == [
            "title": "<notification text>",
            "body": "<notification text>",
        ])
        #expect(aps["category"] as? String == "ALARM")
        #expect(redacted["url"] as? String == "/lovelace/security")
        #expect(other["alert"] as? String == "<notification text>")
    }

    @Test func whatWasTypedInAReplyIsReplaced() throws {
        let eventData: [String: Any] = [
            "actionName": "REPLY",
            "reply_text": "On my way",
            "textInput": "On my way",
            "response_info": "On my way",
            "action_data": ["entity_id": "lock.front_door", "note": "for the plumber"],
        ]

        let redacted = try #require(LogRedaction.scrubValues(in: eventData) as? [String: Any])

        #expect(redacted["actionName"] as? String == "REPLY")
        #expect(redacted["reply_text"] as? String == "<reply text>")
        #expect(redacted["textInput"] as? String == "<reply text>")
        #expect(redacted["response_info"] as? String == "<reply text>")
        #expect(redacted["action_data"] as? [String: String] == [
            "entity_id": "lock.front_door",
            "note": "<redacted>",
        ])
    }

    /// An event and an action carry what the person wrote: their names stay, and what they act on.
    @Test func ofAnEventsAndAnActionsDataTheNamesAreKept() throws {
        let request = WebhookRequest(type: "fire_event", data: [
            "event_type": "door_code_entered",
            "event_data": ["door_code": "4321", "entity_id": "lock.front_door", "nested": ["a": 1]],
        ])
        let action: [String: Any] = [
            "domain": "notify",
            "service": "mobile_app",
            "service_data": ["message": "Garage code is 9876"],
        ]

        let redacted = try #require(LogRedaction.scrubValues(in: request.data) as? [String: Any])
        let eventData = try #require(redacted["event_data"] as? [String: Any])
        let redactedAction = try #require(LogRedaction.scrubValues(in: action) as? [String: Any])

        #expect(redacted["event_type"] as? String == "door_code_entered")
        #expect(eventData["door_code"] as? String == "<redacted>")
        #expect(eventData["entity_id"] as? String == "lock.front_door")
        #expect(eventData["nested"] as? String == "<redacted>")
        #expect(redactedAction["service"] as? String == "mobile_app")
        #expect(redactedAction["service_data"] as? [String: String] == ["message": "<redacted>"])
    }

    @Test func theStateOfAPersonalSensorIsReplaced() throws {
        let sensors: [[String: Any]] = [
            ["unique_id": "connectivity_ssid", "state": "Morgan Family", "icon": "mdi:wifi", "type": "sensor"],
            ["unique_id": "connectivity_bssid", "state": "unavailable"],
            ["unique_id": "geocoded_location", "state": "Museumstraat 19", "attributes": ["Locality": "Amsterdam"]],
            ["unique_id": "health_heart_rate", "state": 62],
            ["unique_id": "battery_level", "state": 100, "attributes": ["Low Power Mode": false]],
        ]

        let redacted = try #require(LogRedaction.scrubValues(in: sensors) as? [[String: Any]])

        #expect(redacted[0]["state"] as? String == "<SSID>")
        #expect(redacted[0]["icon"] as? String == "mdi:wifi")
        // That a sensor has no value is worth reading.
        #expect(redacted[1]["state"] as? String == "unavailable")
        #expect(redacted[2]["state"] as? String == "<address>")
        #expect(redacted[2]["attributes"] as? String == "<redacted>")
        #expect(redacted[3]["state"] as? String == "<health data>")
        #expect(redacted[4]["state"] as? Int == 100)
        #expect(redacted[4]["attributes"] as? [String: Bool] == ["Low Power Mode": false])
    }

    @Test func ofALinksQueryOnlyTheNamesAreKept() throws {
        let link = try #require(
            URL(string: "homeassistant://fire_event/door_code_entered?door_code=4321&person=alex%40example.com")
        )
        let plain = try #require(URL(string: "homeassistant://navigate/lovelace/security"))

        #expect(
            LogRedaction.withoutQueryValues(link) ==
                "homeassistant://fire_event/door_code_entered?door_code=<redacted>&person=<redacted>"
        )
        #expect(LogRedaction.withoutQueryValues(plain) == "homeassistant://navigate/lovelace/security")
    }

    @Test func theHostOfAServerNotYetAddedIsReplaced() throws {
        let url = try #require(URL(string: "https://my-home.example.org:8123/auth/authorize?response_type=code"))
        let file = try #require(URL(string: "file:///tmp/log.txt"))
        let short = try #require(URL(string: "http://ha:8123/auth/hass/ha"))

        #expect(
            LogRedaction.withoutHost(url) == "https://<server URL>:8123/auth/authorize?response_type=code"
        )
        #expect(LogRedaction.withoutHost(file) == "file:///tmp/log.txt")
        // Only where the host stands: a path can hold the same letters.
        #expect(LogRedaction.withoutHost(short) == "http://<server URL>:8123/auth/hass/ha")
    }

    @Test func aValueThatIsNotThereIsLoggedAsSuch() {
        #expect(LogRedaction.redact(nil, as: .ssid) == "nil")
    }

    #if DEBUG
    @Test func debugBuildsLeaveWhatIsPersonalInTheLogs() throws {
        let url = try #require(URL(string: "homeassistant://fire_event/doorbell?person=alex"))

        #expect(LogRedaction.redact("Morgan Family", as: .ssid) == "Morgan Family")
        #expect(LogRedaction.redactHost(of: url) == url.absoluteString)
        #expect(LogRedaction.redactQuery(of: url) == url.absoluteString)
    }
    #endif

    @Test func everyPlaceholderNamesWhatItReplaced() {
        let placeholders = LogRedactionPlaceholder.allCases.map(\.rawValue)

        #expect(Set(placeholders).count == placeholders.count)
        #expect(placeholders.allSatisfy { $0.hasPrefix("<") && $0.hasSuffix(">") && $0.count > 2 })
        #expect(LogRedaction.placeholder == LogRedactionPlaceholder.redacted.rawValue)
        // Each field and each sensor has a word of its own, not the one that says nothing.
        #expect(!LogRedaction.personalKeys.values.contains(.redacted))
        #expect(!LogRedaction.personalSensors.values.contains(.redacted))
    }
}
