import Foundation

public enum LogRedaction {
    public static let placeholder = LogRedactionPlaceholder.redacted.rawValue

    #if DEBUG
    public static let isEnabled = false
    #else
    public static let isEnabled = true
    #endif

    static let sensitiveKeys: Set<String> = [
        "access_token",
        "cloudhook_url",
        "key",
        "push_token",
        "refresh_token",
        "remote_ui_url",
        "secret",
        "session",
        "start_live_activity_token",
        "webhook_id",
        "widgetAuthenticity",
    ]

    /// Fields that carry a password or a client secret, which are taken out of every log, debug
    /// builds' too: the WebSocket logs each message it sends, and changing a password sends the old
    /// and the new one, as adding an application's credentials sends its secret, and Google
    /// Assistant's preferences the PIN that opens doors.
    static let credentialKeys: Set<String> = [
        "client_secret",
        "credential_data",
        "current_password",
        "google_secure_devices_pin",
        "new_password",
        "password",
        "psk",
    ]

    /// Fields that tell where the person is, what their network is or what they named a device,
    /// and what stands in for each: a log says the value was there, not what it was.
    static let personalKeys: [String: LogRedactionPlaceholder] = [
        "assistPrompt": .assistRequest,
        "bssid": .bssid,
        "device_name": .deviceName,
        "externalURL": .externalURL,
        "gps": .coordinates,
        "internalHardwareAddresses": .hardwareAddress,
        "internalSSIDs": .ssid,
        "internalURL": .internalURL,
        "latitude": .latitude,
        "longitude": .longitude,
        "override_device_name": .deviceName,
        "raw_gps": .coordinates,
        "registered_device_name": .deviceName,
        "remoteUIURL": .remoteUIURL,
        "reply_text": .replyText,
        "response_info": .replyText,
        "sourceDeviceName": .deviceName,
        "ssid": .ssid,
        "start_ssid": .ssid,
        "textInput": .replyText,
    ]

    /// Sensors whose state is personal. The others are logged as they are sent.
    static let personalSensors: [String: LogRedactionPlaceholder] = [
        WebhookSensorId.connectivityBSID.rawValue: .bssid,
        WebhookSensorId.connectivityIPAddress.rawValue: .ipAddress,
        WebhookSensorId.connectivitySSID.rawValue: .ssid,
        WebhookSensorId.focusName.rawValue: .focusName,
        WebhookSensorId.frontmostApp.rawValue: .appName,
        WebhookSensorId.geocodedLocation.rawValue: .address,
    ]

    /// What the IDs of the Apple Health sensors start with.
    static let healthSensorPrefix = "health_"

    /// States that say a sensor has no value, which is worth reading in a log.
    static let sensorStatesWithoutValue: Set<String> = ["unavailable", "unknown"]

    /// Data the person wrote themselves, in an automation, a shortcut or a link, and what a
    /// notification carries of it under `homeassistant`: a log keeps its names, and of its values
    /// only what it acts on and the command it gives the app.
    static let freeFormKeys: Set<String> = ["action_data", "event_data", "homeassistant", "service_data"]
    static let keptFreeFormKeys: Set<String> = ["command", "entity_id"]

    /// The text of a notification, as APNs carries it.
    static let notificationAlertKey = "alert"

    private struct Rule {
        let expression: NSRegularExpression
        let template: String
        let anchors: [[UInt8]]

        init?(pattern: String, template: String, anchors: [String]) {
            guard let expression = try? NSRegularExpression(pattern: pattern) else { return nil }
            self.expression = expression
            self.template = template
            self.anchors = anchors.map { Array($0.utf8) }.filter { !$0.isEmpty }
        }
    }

    private final class Matcher {
        let rules: [Rule]
        private let isFirstByte: [Bool]
        private let buckets: [[(anchor: [UInt8], rule: Int)]]

        init(rules: [Rule]) {
            var buckets = Array(repeating: [(anchor: [UInt8], rule: Int)](), count: 256)
            for (index, rule) in rules.prefix(64).enumerated() {
                for anchor in rule.anchors {
                    buckets[Int(anchor[0])].append((anchor, index))
                }
            }
            self.rules = Array(rules.prefix(64))
            self.buckets = buckets
            self.isFirstByte = buckets.map { !$0.isEmpty }
        }

        func applicableRules(in bytes: UnsafeBufferPointer<UInt8>) -> [Rule] {
            guard let base = bytes.baseAddress else { return [] }
            let count = bytes.count
            var found: UInt64 = 0
            isFirstByte.withUnsafeBufferPointer { isFirstByte in
                for position in 0 ..< count where isFirstByte[Int(base[position])] {
                    for (anchor, rule) in buckets[Int(base[position])]
                        where found & (1 << rule) == 0 && anchor.count <= count - position {
                        let isMatch = anchor.withUnsafeBufferPointer {
                            memcmp(base + position, $0.baseAddress!, $0.count) == 0
                        }
                        if isMatch {
                            found |= 1 << rule
                        }
                    }
                }
            }
            guard found != 0 else { return [] }
            return rules.indices.filter { found & (1 << $0) != 0 }.map { rules[$0] }
        }
    }

    private static let builtInRules: [Rule] = {
        let keys = sensitiveKeys.sorted()
        let value = #"(?:\\/|[^"\\\s,;\]\)\}&])+"#
        let keyPattern = keys.map(NSRegularExpression.escapedPattern(for:)).joined(separator: "|")
        let secret = "$1\(placeholder)"
        return [
            Rule(pattern: #"(\bBearer\s+)[^\s"'\\,;]+"#, template: secret, anchors: ["Bearer"]),
            Rule(
                pattern: #"(\b(?:"# + keyPattern + #")\b\\?"?\)?\s*[:=]\s*\\?"?)"# + value,
                template: secret,
                anchors: keys
            ),
            Rule(
                pattern: #"(hooks\.nabu\.casa\\?/)[A-Za-z0-9_=\-]+"#,
                template: secret,
                anchors: ["hooks.nabu.casa"]
            ),
            Rule(
                pattern: #"(api\\?/webhook\\?/)[A-Za-z0-9_\-]+"#,
                template: secret,
                anchors: ["webhook/", #"webhook\/"#]
            ),
            Rule(pattern: #"(APNS token: )[0-9a-fA-F]+"#, template: secret, anchors: ["APNS token: "]),
            Rule(pattern: #"[A-Za-z0-9_\-]+:APA91[A-Za-z0-9_\-]+"#, template: placeholder, anchors: ["APA91"]),
            Rule(
                pattern: #"(?<![A-Za-z0-9.\-])[A-Za-z0-9\-]+\.ui\.nabu\.casa\b"#,
                template: LogRedactionPlaceholder.remoteUIURL.rawValue,
                anchors: [".ui.nabu.casa"]
            ),
            // A token or a signature in the query of a path, as a camera's picture has.
            Rule(
                pattern: #"([?&](?:authSig|token)=)[^&"'\s\\;)]+"#,
                template: secret,
                anchors: ["authSig=", "token="]
            ),
            // A position the way Core Location prints it, in a location or a region.
            Rule(
                pattern: #"<[+-]\d+\.\d+,[+-]\d+\.\d+>"#,
                template: LogRedactionPlaceholder.coordinates.rawValue,
                anchors: ["<+", "<-"]
            ),
            // What was typed or said to Assist, in the message that starts the pipeline.
            Rule(
                pattern: #"("input":\{"text":")(?:[^"\\]|\\.)*"#,
                template: "$1\(LogRedactionPlaceholder.assistRequest.rawValue)",
                anchors: [#""input":{"text":""#]
            ),
            // What a scanned code holds, in the message that hands it to the frontend.
            Rule(
                pattern: #"("rawValue":")(?:[^"\\]|\\.)*"#,
                template: "$1\(LogRedactionPlaceholder.barcode.rawValue)",
                anchors: [#""rawValue":""#]
            ),
        ].compactMap { $0 } + personalRules
    }()

    /// One rule for each placeholder, for the fields it stands in for: a quoted text up to its
    /// closing quote, a list as a whole, anything else up to the next separator. A field without a
    /// value is left to say so.
    private static let personalRules: [Rule] = {
        let value = #"(?:(\\?")(?:[^"\\]|\\.)*|\[[^\]]*\]|(?:\\/|[^"\\\s,;\]\)\}&])+)"#
        return Dictionary(grouping: personalKeys.keys.sorted(), by: { personalKeys[$0] ?? .redacted })
            .sorted { $0.key.rawValue < $1.key.rawValue }
            .compactMap { group in
                Rule(
                    pattern: #"(\b(?:"# + group.value.map(NSRegularExpression.escapedPattern(for:))
                        .joined(separator: "|")
                        + #")\b\\?"?\)?\s*[:=]\s*(?:Optional\()?)(?!nil\b|null\b|<null>|\[\]|""|\\"\\")"# + value,
                    template: "$1$2\(group.key.rawValue)",
                    anchors: group.value
                )
            }
    }()

    /// Applied after the hosts of the app's servers: the address a connection is opened to while
    /// a server is being added, which is not one of them yet.
    private static let fallbackRules: [Rule] = [
        Rule(
            pattern: #"(HAConnectionInfo\(url: [A-Za-z]+://)(?:\[[^\]<]+\]|[^<:/,)\s\[]+)"#,
            template: "$1\(LogRedactionPlaceholder.serverURL.rawValue)",
            anchors: ["HAConnectionInfo(url: "]
        ),
    ].compactMap { $0 }

    private static let credentialRule: Rule? = {
        let keyPattern = credentialKeys.sorted().map(NSRegularExpression.escapedPattern(for:)).joined(separator: "|")
        // A JSON string value, escaped quotes and all.
        return Rule(
            pattern: #"(\"(?:"# + keyPattern + #")\"\s*:\s*\")(?:[^"\\]|\\.)*"#,
            template: "$1\(placeholder)",
            anchors: credentialKeys.sorted()
        )
    }()

    /// What a password is written after in the query of a path: a backup's download carries the
    /// key that decrypts it there, when the server is asked to sign the path and when it answers.
    static let passwordQuery = "password="

    private static let passwordQueryRule: Rule? = Rule(
        // Up to the end of the JSON string the path is in: a password can hold anything, what the
        // server adds after it too.
        pattern: #"([?&]"# + passwordQuery + #")(?:[^"\\]|\\.)*"#,
        template: "$1\(placeholder)",
        anchors: [passwordQuery]
    )

    /// The code a lock or an alarm is given with an action. Only messages that are sent have it under
    /// this name: in what the server says, a `code` is the kind of an error.
    private static let actionCodeRule: Rule? = Rule(
        pattern: #"(\"code\"\s*:\s*\")(?:[^"\\]|\\.)*"#,
        template: "$1\(placeholder)",
        anchors: ["code"]
    )

    /// Takes passwords out of a line, whether or not logs are redacted otherwise.
    public static func redactCredentials(_ text: String) -> String {
        guard credentialKeys.contains(where: text.contains) else {
            return text
        }
        return apply([credentialRule, passwordQueryRule], to: text)
    }

    private static func apply(_ rules: [Rule?], to text: String) -> String {
        let result = NSMutableString(string: text)
        for rule in rules.compactMap({ $0 }) {
            rule.expression.replaceMatches(
                in: result,
                range: NSRange(location: 0, length: result.length),
                withTemplate: rule.template
            )
        }
        return result as String
    }

    /// What the server quotes of a value it refused (`expected str for dictionary value @
    /// data['password']. Got 'hunter2'`), up to the end of the string it is said in.
    private static let refusedValueExpression = try? NSRegularExpression(pattern: #"(Got )(?:[^"\\]|\\.)*"#)

    /// The commands and the subscriptions of which only the name is logged.
    private static let unloggedNames = Set(DashboardServerCommand.unloggedCommands.map(\.rawValue))
        .union(DashboardServerSubscription.unloggedSubscriptions.map(\.rawValue))

    /// Their names, as the WebSocket writes them in its messages.
    private static let unloggedTypes = unloggedNames.map {
        #""type":""# + $0.replacingOccurrences(of: "/", with: #"\/"#) + #"""#
    }

    /// Takes what is secret out of a line the WebSocket logs, whether or not logs are redacted
    /// otherwise: it logs every message it sends in full, and every refusal with the value the
    /// server refused.
    public static func redactWebSocket(_ text: String) -> String {
        if text.hasPrefix(sendingPrefix + "{"), unloggedTypes.contains(where: text.contains) {
            return redactMessage(text)
        }
        if text.hasPrefix(sendingPrefix) {
            return redactFreeForm(inSent: apply([actionCodeRule], to: redactCredentials(text)))
        }
        guard text.hasPrefix("Received: result failure"), let refusedValueExpression else {
            return redactCredentials(text)
        }
        let line = redactCredentials(text)
        return refusedValueExpression.stringByReplacingMatches(
            in: line,
            range: NSRange(line.startIndex..., in: line),
            withTemplate: "$1\(placeholder)"
        )
    }

    private static let sendingPrefix = "Sending: "

    /// What the person wrote in an action or an event the WebSocket sends, when logs are redacted.
    static func redactFreeForm(inSent text: String) -> String {
        isEnabled ? scrubFreeForm(inSent: text) : text
    }

    /// The message with its fields replaced as `scrubValues` does, when it holds data the person
    /// wrote. Any other message is left to the rules every line goes through.
    static func scrubFreeForm(inSent text: String) -> String {
        let json = Data(text.dropFirst(sendingPrefix.count).utf8)
        guard freeFormKeys.contains(where: text.contains),
              let message = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              let data = try? JSONSerialization.data(withJSONObject: scrubValues(in: message), options: .sortedKeys) else {
            return text
        }
        return sendingPrefix + String(decoding: data, as: UTF8.self)
    }

    /// Leaves only the number and the name of a message whose command is not to be logged, and what
    /// it asks the Supervisor for.
    private static func redactMessage(_ text: String) -> String {
        let json = Data(text.dropFirst(sendingPrefix.count).utf8)
        guard let message = try? JSONSerialization.jsonObject(with: json) as? [String: Any],
              let type = message["type"] as? String else {
            return sendingPrefix + placeholder
        }
        // Another command can hold such a name somewhere in what it sends.
        guard unloggedNames.contains(type) else {
            return redactCredentials(text)
        }
        let identifier = message["id"].map { "\($0) " } ?? ""
        let endpoint = (message["endpoint"] as? String).map { " \($0)" } ?? ""
        return "\(sendingPrefix)\(identifier)\(type)\(endpoint) \(placeholder)"
    }

    private static let matcherLock = NSLock()
    private static var matcher = Matcher(rules: builtInRules + fallbackRules)

    public static func redact(_ text: String) -> String {
        isEnabled ? scrub(text) : text
    }

    public static func redact(_ url: URL) -> String {
        redact(url.absoluteString)
    }

    public static func redactToken(_ token: String) -> String {
        isEnabled ? maskToken(token) : token
    }

    public static func redactValues(in value: Any) -> Any {
        isEnabled ? scrubValues(in: value) : value
    }

    /// A value of which a log only needs to know that it was there.
    public static func redact(_ value: String?, as placeholder: LogRedactionPlaceholder) -> String {
        guard let value else { return "nil" }
        return isEnabled ? placeholder.rawValue : value
    }

    /// The address of a server the app does not hold yet, whose host no rule knows to take out.
    public static func redactHost(of url: URL) -> String {
        isEnabled ? withoutHost(url) : url.absoluteString
    }

    /// A link that opened the app, without what its query carries: the names tell what was asked.
    public static func redactQuery(of url: URL) -> String {
        isEnabled ? withoutQueryValues(url) : url.absoluteString
    }

    static func withoutHost(_ url: URL) -> String {
        let text = url.absoluteString
        // Only where the host stands: a path can hold the same letters.
        guard let host = url.host, let scheme = text.range(of: "://"),
              let range = text.range(of: host, range: scheme.upperBound ..< text.endIndex) else {
            return text
        }
        return text.replacingCharacters(in: range, with: LogRedactionPlaceholder.serverURL.rawValue)
    }

    static func withoutQueryValues(_ url: URL) -> String {
        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let items = components?.queryItems ?? []
        var text = String(url.absoluteString.prefix { $0 != "?" && $0 != "#" })
        if !items.isEmpty {
            text += "?" + items.map { "\($0.name)=\(placeholder)" }.joined(separator: "&")
        }
        // An invitation carries the address of its server after the `#`.
        if components?.fragment != nil {
            text += "#" + placeholder
        }
        return text
    }

    /// Takes the hosts of the servers' own addresses out of every line: an external one tells where
    /// the home is reached, an internal one what its network looks like.
    static func updateServerHosts(external: [String], internal: [String]) {
        let external = Set(external.filter { !$0.isEmpty })
        let hostRules = [
            hostsRule(for: external, placeholder: .externalURL),
            hostsRule(for: Set(`internal`.filter { !$0.isEmpty }).subtracting(external), placeholder: .internalURL),
        ]
        let updated = Matcher(rules: builtInRules + hostRules.compactMap { $0 } + fallbackRules)

        matcherLock.lock()
        matcher = updated
        matcherLock.unlock()
    }

    private static func hostsRule(for hosts: Set<String>, placeholder: LogRedactionPlaceholder) -> Rule? {
        let hosts = hosts.sorted { $0.count > $1.count }
        guard !hosts.isEmpty else { return nil }
        return Rule(
            pattern: #"(?<![A-Za-z0-9.\-])(?:"# +
                hosts.map(NSRegularExpression.escapedPattern(for:)).joined(separator: "|") +
                #")(?![A-Za-z0-9\-])"#,
            template: placeholder.rawValue,
            anchors: hosts
        )
    }

    static func scrub(_ text: String) -> String {
        matcherLock.lock()
        let matcher = matcher
        matcherLock.unlock()

        var text = text
        let applicable = text.withUTF8 { matcher.applicableRules(in: $0) }
        guard !applicable.isEmpty else { return text }

        let result = NSMutableString(string: text)
        for rule in applicable {
            rule.expression.replaceMatches(
                in: result,
                range: NSRange(location: 0, length: result.length),
                withTemplate: rule.template
            )
        }
        return result as String
    }

    static func maskToken(_ token: String) -> String {
        "<redacted, ends \(token.suffix(4))>"
    }

    static func scrubValues(in value: Any) -> Any {
        switch value {
        case let dictionary as [String: Any]:
            let sensor = sensorPlaceholder(of: dictionary)
            return dictionary.reduce(into: [String: Any]()) { result, element in
                result[element.key] = scrubValue(element.value, forKey: element.key, sensor: sensor)
            }
        case let dictionary as [AnyHashable: Any]:
            return dictionary.reduce(into: [AnyHashable: Any]()) { result, element in
                let key = element.key.base as? String
                result[element.key] = key.map { scrubValue(element.value, forKey: $0, sensor: nil) }
                    ?? scrubValues(in: element.value)
            }
        case let array as [Any]:
            return array.map(scrubValues(in:))
        case let string as String:
            return scrub(string)
        default:
            return value
        }
    }

    /// What stands in for the state of the sensor a dictionary describes, when it is a personal one.
    private static func sensorPlaceholder(of dictionary: [String: Any]) -> LogRedactionPlaceholder? {
        guard let uniqueID = dictionary["unique_id"] as? String else { return nil }
        return uniqueID.hasPrefix(healthSensorPrefix) ? .healthData : personalSensors[uniqueID]
    }

    private static func scrubValue(_ value: Any, forKey key: String, sensor: LogRedactionPlaceholder?) -> Any {
        if sensitiveKeys.contains(key) {
            return placeholder
        }
        if value is NSNull {
            return value
        }
        if let personal = personalKeys[key] {
            // A list keeps its length, and a field left empty still says so.
            if let list = value as? [String] {
                return list.map { _ in personal.rawValue }
            }
            return (value as? String)?.isEmpty == true ? value : personal.rawValue
        }
        if key == notificationAlertKey {
            // Its fields stay, to tell whether it had a title, a subtitle or only a body.
            let text = LogRedactionPlaceholder.notificationText.rawValue
            if let alert = value as? [String: Any] {
                return alert.mapValues { _ in text }
            }
            return text
        }
        if let sensor, key == "state" {
            return (value as? String).map(sensorStatesWithoutValue.contains) == true ? value : sensor.rawValue
        }
        if sensor != nil, key == "attributes" {
            return placeholder
        }
        if freeFormKeys.contains(key) {
            // A text or a list on its own has no names to keep.
            guard let data = value as? [String: Any] else { return placeholder }
            return data.reduce(into: [String: Any]()) { result, element in
                result[element.key] = keptFreeFormKeys.contains(element.key) ? element.value : placeholder
            }
        }
        return scrubValues(in: value)
    }
}
