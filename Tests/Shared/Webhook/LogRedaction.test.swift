import Foundation
@testable import Shared
import Testing
import XCGLogger

struct LogRedactionTests {
    @Test func redactsBearerTokensInRelayedHeaders() {
        let line = #"    Authorization = "Bearer eyJhbGciOiJIUzI1NiJ9.payload.signature-_x";"#

        #expect(LogRedaction.scrub(line) == #"    Authorization = "Bearer <redacted>";"#)
    }

    @Test func redactsWebhookIdInWebSocketJSON() {
        let line = #"Sending: {"type":"mobile_app\/push_notification_channel","webhook_id":"26a1a8424ce649d2"}"#

        #expect(
            LogRedaction.scrub(line) ==
                #"Sending: {"type":"mobile_app\/push_notification_channel","webhook_id":"<redacted>"}"#
        )
    }

    @Test func redactsWebhookIdInUserInfoDump() {
        let line = #"handled command: [AnyHashable("webhook_id"): 26a1a8424ce649d2, AnyHashable("aps"): [:]]"#

        #expect(
            LogRedaction.scrub(line) ==
                #"handled command: [AnyHashable("webhook_id"): <redacted>, AnyHashable("aps"): [:]]"#
        )
    }

    @Test func redactsPushTokenInDictionaryDescription() {
        let line = #"        "push_token" = "caQ67LCjO0q8:APA91bHQ-x_y";"#

        #expect(LogRedaction.scrub(line) == #"        "push_token" = "<redacted>";"#)
    }

    @Test func redactsCloudhookAndWebhookPaths() {
        let cloudhook = "Relayed POST https://hooks.nabu.casa/gAAAAABqrSU8EChk-_= for the watch: 200"
        let webhook = "POST https://ha.example.com/api/webhook/857e94d5bb2f434d9a29aa59eeb81ee4 → 200"
        let escaped = #"{"text":"https:\/\/ha.example.com\/api\/webhook\/abcdef0123"}"#

        #expect(
            LogRedaction.scrub(cloudhook) ==
                "Relayed POST https://hooks.nabu.casa/<redacted> for the watch: 200"
        )
        #expect(LogRedaction.scrub(webhook) == "POST https://ha.example.com/api/webhook/<redacted> → 200")
        #expect(
            LogRedaction.scrub(escaped) ==
                #"{"text":"https:\/\/ha.example.com\/api\/webhook\/<redacted>"}"#
        )
    }

    @Test func redactsWidgetAuthenticityQueryItem() throws {
        let url = try #require(
            URL(string: "homeassistant://navigate/?server=abc&widgetAuthenticity=3359234A-D0A8&more-info=1")
        )

        #expect(
            LogRedaction.scrub(url.absoluteString) ==
                "homeassistant://navigate/?server=abc&widgetAuthenticity=<redacted>&more-info=1"
        )
    }

    @Test func redactsApnsTokenLines() {
        let line = "Successfully registered for push notifications! APNS token: 27d3ed2bb0659913da42"

        #expect(
            LogRedaction.scrub(line) == "Successfully registered for push notifications! APNS token: <redacted>"
        )
    }

    @Test func redactsFirebaseTokensInRegistrationLogs() {
        let refreshed = "Firebase registration token refreshed, new token: caQ67LCjO0q8hCk:APA91bHQXvDO18-K_x"
        let changed = "FCM token has changed from dGVzdA-1_x:APA91bOld_token-1 to caQ67LCjO0q8hCk:APA91bNew-2"

        #expect(LogRedaction.scrub(refreshed) == "Firebase registration token refreshed, new token: <redacted>")
        #expect(LogRedaction.scrub(changed) == "FCM token has changed from <redacted> to <redacted>")
    }

    @Test func leavesNonSecretValuesAlone() {
        let line = #"sending to 857e94d5bb2f434d: ["push_url": "https://example.com/push", "webhook_secret": "x"]"#

        #expect(LogRedaction.scrub(line) == line)
    }

    @Test func redactsSensitiveValuesInNestedDictionaries() throws {
        let value: [String: Any] = [
            "app_data": ["push_token": "abc", "push_url": "https://example.com"],
            "cloudhook_url": "https://hooks.nabu.casa/gAAAA",
            "name": "Kitchen",
        ]

        let redacted = try #require(LogRedaction.scrubValues(in: value) as? [String: Any])
        let appData = try #require(redacted["app_data"] as? [String: Any])

        #expect(appData["push_token"] as? String == LogRedaction.placeholder)
        #expect(appData["push_url"] as? String == "https://example.com")
        #expect(redacted["cloudhook_url"] as? String == LogRedaction.placeholder)
        #expect(redacted["name"] as? String == "Kitchen")
    }

    @Test func redactsSensitiveValuesInUserInfo() throws {
        let userInfo: [AnyHashable: Any] = ["webhook_id": "abc", 1: "kept"]

        let redacted = try #require(LogRedaction.scrubValues(in: userInfo) as? [AnyHashable: Any])

        #expect(redacted["webhook_id"] as? String == LogRedaction.placeholder)
        #expect(redacted[1] as? String == "kept")
    }

    @Test func maskTokenKeepsOnlyTheLastFourCharacters() {
        #expect(LogRedaction.maskToken("27d3ed2bb0659913da42074f") == "<redacted, ends 074f>")
    }

    #if DEBUG
    @Test func debugBuildsLeaveLogsUntouched() {
        let line = "Relayed POST https://hooks.nabu.casa/gAAAAABq for the watch: 200"
        let request = WebhookRequest(
            type: "update_registration",
            data: ["app_data": ["push_token": "caQ67:APA91"]]
        )

        let url = URL(string: "https://hooks.nabu.casa/gAAAAABq")

        #expect(!LogRedaction.isEnabled)
        #expect(LogRedaction.redact(line) == line)
        #expect(url.map { LogRedaction.redact($0) } == "https://hooks.nabu.casa/gAAAAABq")
        #expect(LogRedaction.redactToken("27d3ed2bb0659913") == "27d3ed2bb0659913")
        #expect(LogRedaction.redactValues(in: ["push_token": "caQ67:APA91"]) as? [String: String] == [
            "push_token": "caQ67:APA91",
        ])
        #expect(String(describing: request).contains("caQ67:APA91"))
    }
    #endif

    @Test func redactsRemoteUIHosts() {
        let line = #"connecting using HAConnectionInfo(url: https://abc123def.ui.nabu.casa/api/websocket)"#

        #expect(
            LogRedaction.scrub(line) ==
                #"connecting using HAConnectionInfo(url: https://<remote UI URL>/api/websocket)"#
        )
    }

    /// One test for both kinds of address: the hosts are held in one place, which two tests running
    /// at once would take from each other.
    @Test func redactsHostsOfObservedServers() {
        let servers = FakeServerManager()
        var info = ServerInfo.fake()
        info.connection.set(address: URL(string: "https://observed-home.example.net:8123"), for: .external)
        info.connection.set(address: URL(string: "http://192.168.50.16:8123"), for: .internal)
        servers.add(identifier: "observed", serverInfo: info)
        var same = ServerInfo.fake()
        same.connection.set(address: URL(string: "https://both-ways.example.net"), for: .external)
        same.connection.set(address: URL(string: "https://both-ways.example.net"), for: .internal)
        servers.add(identifier: "same", serverInfo: same)
        let observer = LogRedactionServerObserver()
        let line = "Evaluating server trust for: observed-home.example.net, https://observed-home.example.net:8123/api"
        let local = "Requesting webView navigation to http://192.168.50.16:8123, or https://both-ways.example.net"

        observer.start(observing: servers, isEnabled: false)
        #expect(LogRedaction.scrub(line) == line)
        #expect(LogRedaction.scrub(local) == local)

        observer.start(observing: servers, isEnabled: true)
        #expect(
            LogRedaction.scrub(line) ==
                "Evaluating server trust for: <external URL>, https://<external URL>:8123/api"
        )
        #expect(LogRedaction.scrub("https://not-observed-home.example.net") == "https://not-observed-home.example.net")
        // An address used both ways is named as the one that tells more.
        #expect(
            LogRedaction.scrub(local) ==
                "Requesting webView navigation to http://<internal URL>:8123, or https://<external URL>"
        )
        // Another device of the same network is not the server.
        #expect(LogRedaction.scrub("http://192.168.50.160:8123") == "http://192.168.50.160:8123")
        // An address already named is not named again as that of a server being added.
        #expect(
            LogRedaction.scrub("connecting using HAConnectionInfo(url: http://192.168.50.16:8123)") ==
                "connecting using HAConnectionInfo(url: http://<internal URL>:8123)"
        )

        servers.removeAll()
        servers.notify()
        #expect(LogRedaction.scrub(line) == line)
        #expect(LogRedaction.scrub(local) == local)
    }

    @Test func fileFormatterRedactsWrittenLines() {
        var details = LogDetails(
            level: .info,
            date: Date(),
            message: "",
            functionName: "",
            fileName: "",
            lineNumber: 0
        )
        var message = "Relayed POST https://hooks.nabu.casa/gAAAAABq for the watch: 200"

        LogRedactionFormatter().format(logDetails: &details, message: &message)

        #expect(message == "Relayed POST https://hooks.nabu.casa/<redacted> for the watch: 200")
        #expect(LogRedactionFormatter().debugDescription == "LogRedactionFormatter")
    }

    /// Debug builds redact nothing else, but a password never reaches a log.
    @Test func passwordsAreAlwaysRedacted() {
        let line = #"Sending: {"current_password":"old \"pw\" 1","id":12,"new_password":"n\/w","type":"#
            + #""config\/auth_provider\/homeassistant\/change_password"}"#

        #expect(
            LogRedaction.redactCredentials(line) ==
                #"Sending: {"current_password":"<redacted>","id":12,"new_password":"<redacted>","type":"#
                + #""config\/auth_provider\/homeassistant\/change_password"}"#
        )
        #expect(LogRedaction.redactCredentials(#"{"password": "secret"}"#) == #"{"password": "<redacted>"}"#)
    }

    /// Adding an application's credentials sends its client secret, which never reaches a log.
    @Test func clientSecretsAreAlwaysRedacted() {
        let line = #"Sending: {"client_id":"abc","client_secret":"s3cr\"et","domain":"nest","id":7,"type":"#
            + #""application_credentials\/create"}"#

        #expect(
            LogRedaction.redactCredentials(line) ==
                #"Sending: {"client_id":"abc","client_secret":"<redacted>","domain":"nest","id":7,"type":"#
                + #""application_credentials\/create"}"#
        )
        let created = #"Sending: {"id":9,"password":"hunter2","type":"config\/auth_provider\/homeassistant\/create"}"#
        #expect(!LogRedaction.redactCredentials(created).contains("hunter2"))
        let network = #"{"wifi":{"auth":"wpa-psk","psk":"hunter2","ssid":"Home"}}"#
        #expect(
            LogRedaction.redactCredentials(network)
                == #"{"wifi":{"auth":"wpa-psk","psk":"<redacted>","ssid":"Home"}}"#
        )
    }

    /// The PIN Google Assistant asks for before it opens a door goes out with Cloud's preferences.
    @Test func thePINOfSecureDevicesIsAlwaysRedacted() {
        let line = #"Sending: {"google_secure_devices_pin":"4821","id":7,"type":"cloud\/update_prefs"}"#
        #expect(
            LogRedaction.redactCredentials(line)
                == #"Sending: {"google_secure_devices_pin":"<redacted>","id":7,"type":"cloud\/update_prefs"}"#
        )
        let removed = #"Sending: {"google_secure_devices_pin":null,"id":8,"type":"cloud\/update_prefs"}"#
        #expect(LogRedaction.redactCredentials(removed) == removed)
    }

    /// A backup's download carries the key that decrypts it in its path, which never reaches a
    /// log: neither when the path is sent to be signed nor when it comes back signed.
    @Test func aPasswordInAPathsQueryIsAlwaysRedacted() {
        let sent = #"Sending: {"id":7,"path":"\/api\/backup\/download\/abc?agent_id=backup.local&password=KEY-12&34","#
            + #""type":"auth\/sign_path"}"#
        #expect(
            LogRedaction.redactCredentials(sent) ==
                #"Sending: {"id":7,"path":"\/api\/backup\/download\/abc?agent_id=backup.local&password=<redacted>","#
                + #""type":"auth\/sign_path"}"#
        )
        let signed =
            #"Received: {"path":"/api/backup/download/abc?agent_id=backup.local&password=KEY-1234&authSig=ey.J"}"#
        #expect(
            LogRedaction.redactCredentials(signed) ==
                #"Received: {"path":"/api/backup/download/abc?agent_id=backup.local&password=<redacted>"}"#
        )
        // The key can hold what the signature starts with.
        let odd = #"Sending: {"path":"\/api\/backup\/download\/abc?password=KEY&authSig=12","type":"auth\/sign_path"}"#
        #expect(
            LogRedaction.redactCredentials(odd) ==
                #"Sending: {"path":"\/api\/backup\/download\/abc?password=<redacted>","type":"auth\/sign_path"}"#
        )
        #expect(!LogRedaction.redactCredentials("GET /x?password=KEY-1234").contains("KEY-1234"))
        #expect(LogRedaction.redactCredentials("GET /x?password=KEY-1234") == "GET /x?password=<redacted>")
    }

    @Test func linesWithoutPasswordsAreLeftAlone() {
        let line = #"Sending: {"id":3,"type":"get_states"}"#

        #expect(LogRedaction.redactCredentials(line) == line)
    }

    /// Of a command that carries a password or a secret, the WebSocket's log keeps only the name.
    @Test(arguments: DashboardServerCommand.unloggedCommands)
    func ofACommandWithASecretOnlyTheNameIsLogged(command: DashboardServerCommand) {
        let type = command.rawValue.replacingOccurrences(of: "/", with: #"\/"#)
        let line = #"Sending: {"id":9,"type":""# + type + #"","value":"hunter2"}"#

        #expect(LogRedaction.redactWebSocket(line) == "Sending: 9 \(command.rawValue) <redacted>")
    }

    /// So it does of a subscription that carries a key or a code.
    @Test(arguments: DashboardServerSubscription.unloggedSubscriptions)
    func ofASubscriptionWithASecretOnlyTheNameIsLogged(subscription: DashboardServerSubscription) {
        let type = subscription.rawValue.replacingOccurrences(of: "/", with: #"\/"#)
        let line = #"Sending: {"id":9,"qr_code_string":"hunter2","type":""# + type + #""}"#

        #expect(LogRedaction.redactWebSocket(line) == "Sending: 9 \(subscription.rawValue) <redacted>")
    }

    /// An action is logged without the code it gives a lock or an alarm, and without the credential
    /// it adds to a lock.
    @Test func anActionIsLoggedWithoutItsCode() {
        let unlock = #"Sending: {"domain":"lock","id":6,"service":"unlock","service_data":{"code":"12\"34"},"#
            + #""type":"call_service"}"#
        #expect(
            LogRedaction.redactWebSocket(unlock) ==
                #"Sending: {"domain":"lock","id":6,"service":"unlock","service_data":{"code":"<redacted>"},"#
                + #""type":"call_service"}"#
        )
        let credential = #"Sending: {"id":6,"service_data":{"credential_data":"1234","credential_type":"pin"},"#
            + #""type":"call_service"}"#
        #expect(
            LogRedaction.redactWebSocket(credential) ==
                #"Sending: {"id":6,"service_data":{"credential_data":"<redacted>","credential_type":"pin"},"#
                + #""type":"call_service"}"#
        )
    }

    /// The Supervisor's settings hold passwords under names of their own: what is asked of it is
    /// logged, what it is given is not.
    @Test func ofARequestToTheSupervisorOnlyTheEndpointIsLogged() {
        let line = #"Sending: {"data":{"options":{"pin":"hunter2"}},"endpoint":"\/addons\/core_ssh\/options","id":5,"#
            + #""method":"post","type":"supervisor\/api"}"#

        #expect(LogRedaction.redactWebSocket(line) == "Sending: 5 supervisor/api /addons/core_ssh/options <redacted>")
    }

    @Test func aMessageThatOnlyNamesSuchACommandIsLogged() {
        let line = #"Sending: {"data":{"type":"config\/auth_provider\/homeassistant\/create"},"id":4,"password":"#
            + #""hunter2","type":"fire_event"}"#

        #expect(
            LogRedaction.redactWebSocket(line)
                == #"Sending: {"data":{"type":"config\/auth_provider\/homeassistant\/create"},"id":4,"password":"#
                + #""<redacted>","type":"fire_event"}"#
        )
    }

    @Test func aMessageThatCannotBeReadIsNotLogged() {
        let line = #"Sending: {"type":"application_credentials\/create","secret":"hunter2"#

        #expect(LogRedaction.redactWebSocket(line) == "Sending: <redacted>")
    }

    /// The server quotes the value it refused, which the WebSocket logs twice.
    @Test func aRefusedValueIsNotLogged() {
        let line = #"Received: result failure 12: external(HAKit.HAError.ExternalError(code: "invalid_format", "#
            + #"message: "expected str @ data[\'password\']. Got \'hunter2 \"x\"\'")) via {"id":12,"error":"#
            + #"{"code":"invalid_format","message":"expected str @ data['password']. Got 'hunter2 \"x\"'"}}"#

        #expect(
            LogRedaction.redactWebSocket(line)
                == #"Received: result failure 12: external(HAKit.HAError.ExternalError(code: "invalid_format", "#
                + #"message: "expected str @ data[\'password\']. Got <redacted>")) via {"id":12,"error":"#
                + #"{"code":"invalid_format","message":"expected str @ data['password']. Got <redacted>"}}"#
        )
    }

    @Test(arguments: [
        #"Sending: {"id":3,"type":"get_states"}"#, "Received: result success 3", "Received: event: for 3",
        #"Sending: {"id":3,"text":"Got it","type":"fire_event"}"#,
    ])
    func theWebSocketsOtherLinesAreLeftAlone(line: String) {
        #expect(LogRedaction.redactWebSocket(line) == line)
    }
}
