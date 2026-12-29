import Foundation
@testable import HomeAssistant
@testable import Shared
import Testing

/// The parts of the Supervisor's API the Apps pages may call, and with what: every decision of the
/// allowlist the hidden intents send through.
struct AppsSupervisorEndpointTests {
    private func allows(_ fields: [String: Any]) -> Bool {
        AppsSupervisorEndpoint.allows(fields: fields)
    }

    @Test func theEndpointsAreTheFrontends() {
        #expect(AppsSupervisorEndpoint.allCases.map(\.rawValue) == [
            "/addons", "/jobs/info", "/store/reload", "/store", "/store/repositories",
            "/store/repositories/{slug}", "/docker/registries", "/docker/registries/{host}",
            "/addons/{slug}/install",
            "/addons/{slug}/info", "/addons/{slug}/stats",
            "/addons/{slug}/options/validate", "/addons/{slug}/start", "/addons/{slug}/stop",
            "/addons/{slug}/restart", "/addons/{slug}/rebuild", "/addons/{slug}/uninstall",
            "/addons/{slug}/options", "/addons/{slug}/security", "/hardware/audio",
        ])
        #expect(
            AppsSupervisorEndpoint.Configuration.allCases.map(\.rawValue)
                == ["options", "network", "audio_input", "audio_output"]
        )
        #expect(AppsSupervisorEndpoint.maximumPort == 65535)
        #expect(AppsSupervisorEndpoint.Method.allCases.map(\.rawValue) == ["get", "post", "delete"])
        #expect(AppsSupervisorEndpoint.Login.allCases.map(\.rawValue) == ["username", "password"])
        #expect(AppsSupervisorEndpoint.repositoryField == "repository")
        #expect(AppsSupervisorEndpoint.Field.allCases.map(\.rawValue) == ["endpoint", "method", "data", "timeout"])
        #expect(
            AppsSupervisorEndpoint.Setting.allCases.map(\.rawValue)
                == ["boot", "watchdog", "auto_update", "ingress_panel"]
        )
        #expect(AppsSupervisorEndpoint.Boot.allCases.map(\.rawValue) == ["auto", "manual"])
        #expect(AppsSupervisorEndpoint.removeConfigurationField == "remove_config")
        #expect(AppsSupervisorEndpoint.protectedField == "protected")
        #expect(
            AppsRESTEndpoint.allCases.map(\.rawValue)
                == ["hassio/addons/{slug}/changelog", "hassio/addons/{slug}/documentation"]
        )
    }

    @Test func aReadingIsAGetARemovalADeleteAndAnythingElseAPost() {
        let reads: Set<AppsSupervisorEndpoint> = [.apps, .jobs, .store, .info, .stats, .audioHardware]
        let lists: Set<AppsSupervisorEndpoint> = [.repositories, .registries]
        let removals: Set<AppsSupervisorEndpoint> = [.repository, .registry]
        for endpoint in AppsSupervisorEndpoint.allCases {
            let methods: Set<AppsSupervisorEndpoint.Method> = if reads.contains(endpoint) {
                [.get]
            } else if lists.contains(endpoint) {
                [.get, .post]
            } else if removals.contains(endpoint) {
                [.delete]
            } else {
                [.post]
            }
            #expect(endpoint.methods == methods, "\(endpoint)")
        }
        let long: Set<AppsSupervisorEndpoint> = [
            .reloadStore, .store, .repositories, .repository, .install, .start, .stop, .restart, .rebuild,
            .uninstall,
        ]
        for endpoint in AppsSupervisorEndpoint.allCases {
            #expect(endpoint.waitsWithoutLimit == long.contains(endpoint), "\(endpoint)")
        }
    }

    @Test(arguments: ["core_mosquitto", "a0d7b954_ssh", "local_my-app", "5c53de3b_esphome.dev", "_x", "A1"])
    func aSlugIsRead(slug: String) {
        #expect(AppsSupervisorEndpoint.isSlug(slug))
        #expect(AppsSupervisorEndpoint.endpoint(path: "/addons/\(slug)/info")?.name == slug)
        #expect(AppsSupervisorEndpoint.endpoint(path: "/store/repositories/\(slug)")?.name == slug)
    }

    @Test(arguments: [
        "", ".", "..", "a..b", "-a", ".a", "a/b", "a b", "a?b", "a%2Fb", "a#b", "{slug}", "ä", "a\nb",
        String(repeating: "a", count: 129),
    ])
    func whatIsNoSlugIsRefused(slug: String) {
        #expect(!AppsSupervisorEndpoint.isSlug(slug))
        #expect(AppsSupervisorEndpoint.endpoint(path: "/addons/\(slug)/info") == nil)
        #expect(!allows(["endpoint": "/addons/\(slug)/start", "method": "post"]))
        #expect(!allows(["endpoint": "/store/repositories/\(slug)", "method": "delete"]))
        #expect(AppsRESTEndpoint.endpoint(path: "hassio/addons/\(slug)/changelog") == nil)
    }

    @Test func aPathIsItsEndpoint() {
        for endpoint in AppsSupervisorEndpoint.allCases {
            let path = endpoint.rawValue.replacingOccurrences(of: "{slug}", with: "core_ssh")
                .replacingOccurrences(of: "{host}", with: "ghcr.io")
            let found = AppsSupervisorEndpoint.endpoint(path: path)
            #expect(found?.endpoint == endpoint, "\(path)")
            let name: String? = if endpoint.rawValue.contains("{slug}") {
                "core_ssh"
            } else {
                endpoint.rawValue.contains("{host}") ? "ghcr.io" : nil
            }
            #expect(found?.name == name, "\(path)")
        }
    }

    @Test(arguments: [
        "/host/reboot", "/host/shutdown", "/supervisor/restart", "/supervisor/update", "/core/restart",
        "/backups/new/full", "/network/info", "/os/update", "/addons/core_ssh", "/addons/core_ssh/update",
        "/addons/core_ssh/stdin", "/addons/core_ssh/info/extra", "/addons/core_ssh/options/config",
        "/addons/{slug}/info", "addons/core_ssh/info", "/addons//info", "/addons/core_ssh/info?x=1",
        "/store/repositories/", "/store/repositories/a/b", "/store/repositories/{slug}", "/store/addons/core_ssh",
        "/docker/info", "/docker/options", "/docker/registries/", "/docker/registries/{host}",
        "/docker/registries/ghcr.io/x", "/store/reload/x", "/addons/", "/jobs/info/", "", "/",
        "/addons/core_ssh/install/x", "/store/",
    ])
    func anyOtherPathIsRefused(path: String) {
        #expect(AppsSupervisorEndpoint.endpoint(path: path) == nil)
        #expect(!allows(["endpoint": path, "method": "get"]))
        #expect(!allows(["endpoint": path, "method": "post"]))
    }

    @Test func aReadingIsSentNothing() {
        #expect(allows(["endpoint": "/addons", "method": "get"]))
        #expect(allows(["endpoint": "/jobs/info", "method": "get"]))
        #expect(allows(["endpoint": "/addons/core_ssh/info", "method": "get"]))
        #expect(allows(["endpoint": "/addons/core_ssh/stats", "method": "get"]))
        #expect(allows(["endpoint": "/addons/core_ssh/options/validate", "method": "post"]))
        #expect(allows(["endpoint": "/hardware/audio", "method": "get"]))
        #expect(!allows(["endpoint": "/hardware/audio", "method": "post"]))
        #expect(!allows(["endpoint": "/hardware/info", "method": "get"]))
        // The options to validate before they are saved, and nothing that is not options.
        #expect(allows([
            "endpoint": "/addons/core_ssh/options/validate", "method": "post", "data": ["password": "s3cret"],
        ]))
        #expect(!allows(["endpoint": "/addons/core_ssh/options/validate", "method": "post", "data": ["a"]]))
        #expect(!allows(["endpoint": "/addons/core_ssh/options/validate", "method": "get"]))
        // Not with another method, with data, with a time limit of its own, or with a field more.
        #expect(!allows(["endpoint": "/addons", "method": "post"]))
        #expect(!allows(["endpoint": "/addons", "method": "delete"]))
        #expect(!allows(["endpoint": "/addons", "method": "GET"]))
        #expect(!allows(["endpoint": "/addons"]))
        #expect(!allows(["method": "get"]))
        #expect(!allows(["endpoint": "/addons/core_ssh/info", "method": "get", "data": ["x": 1]]))
        #expect(!allows(["endpoint": "/addons/core_ssh/info", "method": "get", "timeout": NSNull()]))
        #expect(!allows(["endpoint": "/addons/core_ssh/info", "method": "get", "force_rest": true]))
    }

    @Test func anActionMayWaitWithoutALimitAndIsSentNothing() {
        for action in ["start", "stop", "restart", "rebuild"] {
            let path = "/addons/core_ssh/\(action)"
            #expect(allows(["endpoint": path, "method": "post", "timeout": NSNull()]), "\(action)")
            #expect(allows(["endpoint": path, "method": "post"]), "\(action)")
            #expect(!allows(["endpoint": path, "method": "get"]), "\(action)")
            #expect(!allows(["endpoint": path, "method": "post", "timeout": 5]), "\(action)")
            #expect(!allows(["endpoint": path, "method": "post", "data": [:] as [String: Any]]), "\(action)")
        }
        #expect(allows(["endpoint": "/store/reload", "method": "post", "timeout": NSNull()]))
        // The store is read, and an app installed, for as long as the Supervisor takes.
        #expect(allows(["endpoint": "/store", "method": "get", "timeout": NSNull()]))
        #expect(allows(["endpoint": "/store", "method": "get"]))
        #expect(!allows(["endpoint": "/store", "method": "post"]))
        #expect(!allows(["endpoint": "/store", "method": "get", "data": ["x": 1]]))
        #expect(allows(["endpoint": "/addons/core_samba/install", "method": "post", "timeout": NSNull()]))
        #expect(!allows(["endpoint": "/addons/core_samba/install", "method": "get"]))
        #expect(!allows(["endpoint": "/addons/core_samba/install", "method": "post", "data": ["x": 1]]))
        #expect(!allows(["endpoint": "/addons/core_samba/install", "method": "post", "timeout": 5]))
        #expect(!allows(["endpoint": "/store/reload", "method": "get"]))
    }

    @Test func anUninstallSaysWhetherTheConfigurationGoes() {
        let path = "/addons/core_ssh/uninstall"
        #expect(allows(["endpoint": path, "method": "post", "timeout": NSNull(), "data": ["remove_config": true]]))
        #expect(allows(["endpoint": path, "method": "post", "data": ["remove_config": false]]))
        #expect(!allows(["endpoint": path, "method": "post"]))
        #expect(!allows(["endpoint": path, "method": "post", "data": [:] as [String: Any]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["remove_config": 1]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["remove_config": "true"]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["remove_config": true, "x": 1]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": [true]]))
    }

    @Test func oneSettingIsChangedAtATime() {
        let path = "/addons/core_ssh/options"
        func options(_ data: Any) -> Bool {
            allows(["endpoint": path, "method": "post", "data": data])
        }
        #expect(options(["boot": "auto"]))
        #expect(options(["boot": "manual"]))
        #expect(options(["watchdog": true]))
        #expect(options(["auto_update": false]))
        #expect(options(["ingress_panel": true]))
        // Not another setting, not two, not another value.
        #expect(!options(["hostname": "x"]))
        #expect(!options(["options": ["password": "s3cret"], "watchdog": true]))
        #expect(!options(["boot": "auto", "watchdog": true]))
        #expect(!options(["boot": "manual_only"]))
        #expect(!options(["boot": true]))
        #expect(!options(["watchdog": "yes"]))
        #expect(!options(["watchdog": 1]))
        #expect(!options([:] as [String: Any]))
        #expect(!options("boot"))
        #expect(!allows(["endpoint": path, "method": "post"]))
        #expect(!allows(["endpoint": path, "method": "post", "timeout": NSNull(), "data": ["watchdog": true]]))
    }

    @Test func aPartOfTheConfigurationIsSavedOnItsOwn() {
        func options(_ data: Any) -> Bool {
            allows(["endpoint": "/addons/core_ssh/options", "method": "post", "data": data])
        }
        // The app's own options, whatever they hold, or `null` for the defaults.
        #expect(options(["options": ["logins": [["username": "ada", "password": "s3cret"]], "port": 1883]]))
        #expect(options(["options": [:] as [String: Any]]))
        #expect(options(["options": NSNull()]))
        #expect(!options(["options": ["a"]]))
        #expect(!options(["options": "x"]))
        // The ports: each a port or `null`, or `null` for the defaults.
        #expect(options(["network": ["1883/tcp": 1883, "8884/tcp": NSNull()]]))
        #expect(options(["network": ["1883/tcp": 0, "8883/tcp": 65535]]))
        #expect(options(["network": NSNull()]))
        #expect(!options(["network": ["1883/tcp": 65536]]))
        #expect(!options(["network": ["1883/tcp": -1]]))
        #expect(!options(["network": ["1883/tcp": "1883"]]))
        #expect(!options(["network": ["1883/tcp": true]]))
        #expect(!options(["network": ["1883/tcp": 18.5]]))
        #expect(!options(["network": [1883]]))
        // The two audio devices together, each a name or `null`.
        #expect(options(["audio_input": "mic", "audio_output": NSNull()]))
        #expect(options(["audio_input": NSNull(), "audio_output": NSNull()]))
        #expect(!options(["audio_input": "mic"]))
        #expect(!options(["audio_input": 1, "audio_output": NSNull()]))
        // Never two parts at once, nor a part with a setting.
        #expect(!options(["options": NSNull(), "network": NSNull()]))
        #expect(!options(["network": NSNull(), "boot": "auto"]))
        #expect(!options(["audio_input": "a", "audio_output": "b", "watchdog": true]))
    }

    @Test func protectionModeIsSetWithItsOneFlag() {
        let path = "/addons/core_ssh/security"
        #expect(allows(["endpoint": path, "method": "post", "data": ["protected": true]]))
        #expect(allows(["endpoint": path, "method": "post", "data": ["protected": false]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["protected": 0]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["protected": false, "apparmor": "disable"]]))
        #expect(!allows(["endpoint": path, "method": "post"]))
        #expect(!allows(["endpoint": path, "method": "get"]))
    }

    @Test func aRepositoryIsAddedByItsAddressAndRemovedByItsSlug() {
        let path = "/store/repositories"
        let address = "https://github.com/someone/apps"
        #expect(allows(["endpoint": path, "method": "get", "timeout": NSNull()]))
        #expect(allows(["endpoint": path, "method": "post", "timeout": NSNull(), "data": ["repository": address]]))
        #expect(allows(["endpoint": path + "/a0d7b954", "method": "delete", "timeout": NSNull()]))
        #expect(!allows(["endpoint": path, "method": "get", "data": ["repository": address]]))
        #expect(!allows(["endpoint": path, "method": "delete"]))
        #expect(!allows(["endpoint": path, "method": "post"]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["repository": ""]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["repository": 1]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["repository": [address]]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["url": address]]))
        #expect(!allows(["endpoint": path, "method": "post", "data": ["repository": address, "x": 1]]))
        #expect(!allows(["endpoint": path + "/a0d7b954", "method": "get"]))
        #expect(!allows(["endpoint": path + "/a0d7b954", "method": "post"]))
        #expect(!allows(["endpoint": path + "/a0d7b954", "method": "delete", "data": ["x": 1]]))
    }

    @Test(arguments: ["ghcr.io", "registry.example.com:5000", "localhost:5000", "192.0.2.4:443", "my-registry"])
    func aRegistrysHostIsRead(host: String) {
        #expect(AppsSupervisorEndpoint.isRegistryHost(host))
        #expect(AppsSupervisorEndpoint.endpoint(path: "/docker/registries/\(host)")?.name == host)
        #expect(allows(["endpoint": "/docker/registries/\(host)", "method": "delete"]))
    }

    @Test(arguments: [
        "", "..", "a..b", ":5000", "ghcr.io:", "ghcr.io:0", "ghcr.io:65536", "ghcr.io:x", "ghcr.io:+1", "ghcr.io:1:2",
        "https://ghcr.io", "ghcr.io/path", "a b", "ghcr.io?x=1", "user@ghcr.io", "{host}",
    ])
    func whatIsNoRegistrysHostIsRefused(host: String) {
        #expect(!AppsSupervisorEndpoint.isRegistryHost(host))
        #expect(!allows(["endpoint": "/docker/registries/\(host)", "method": "delete"]))
        #expect(!allows([
            "endpoint": "/docker/registries", "method": "post",
            "data": [host: ["username": "ada", "password": "s3cret"]],
        ]))
    }

    @Test func aRegistryIsAddedWithItsOneLogin() {
        func add(_ data: Any) -> Bool {
            allows(["endpoint": "/docker/registries", "method": "post", "data": data])
        }
        let login = ["username": "ada", "password": "s3cret"]
        #expect(allows(["endpoint": "/docker/registries", "method": "get"]))
        #expect(add(["ghcr.io": login]))
        #expect(!add(["ghcr.io": login, "docker.io": login]))
        #expect(!add([:] as [String: Any]))
        #expect(!add(login))
        #expect(!add(["ghcr.io": ["username": "ada"]]))
        #expect(!add(["ghcr.io": ["username": "ada", "password": ""]]))
        #expect(!add(["ghcr.io": ["username": "ada", "password": 1] as [String: Any]]))
        #expect(!add(["ghcr.io": ["username": "ada", "password": "s3cret", "x": "y"]]))
        #expect(!add(["ghcr.io": "ada:s3cret"]))
        #expect(!allows(["endpoint": "/docker/registries", "method": "post"]))
        #expect(!allows(["endpoint": "/docker/registries", "method": "get", "data": ["ghcr.io": login]]))
        #expect(!allows(["endpoint": "/docker/registries", "method": "get", "timeout": NSNull()]))
        #expect(!allows(["endpoint": "/docker/registries", "method": "delete"]))
        #expect(!allows(["endpoint": "/docker/registries/ghcr.io", "method": "post", "data": login]))
        #expect(!allows(["endpoint": "/docker/registries/ghcr.io", "method": "delete", "data": login]))
    }

    @Test func theChangelogAndTheDocumentationAreThePathsRead() {
        let documentation = AppsRESTEndpoint.endpoint(path: "hassio/addons/core_ssh/documentation")
        #expect(documentation?.endpoint == .documentation)
        #expect(documentation?.slug == "core_ssh")
        #expect(AppsRESTEndpoint.documentation.components(slug: "a_b") == ["hassio", "addons", "a_b", "documentation"])
        let found = AppsRESTEndpoint.endpoint(path: "hassio/addons/core_ssh/changelog")
        #expect(found?.endpoint == .changelog)
        #expect(found?.slug == "core_ssh")
        #expect(
            AppsRESTEndpoint.changelog
                .components(slug: "core_ssh") == ["hassio", "addons", "core_ssh", "changelog"]
        )
        for path in [
            "hassio/addons/core_ssh/logs", "hassio/addons/core_ssh/icon",
            "hassio/addons/core_ssh/changelog/x", "hassio/addons/core_ssh", "hassio/host/logs", "hassio/backups",
            "/hassio/addons/core_ssh/changelog", "hassio/addons/core_ssh/changelog?x=1", "error_log", "",
            "hassio/addons/{slug}/changelog", "hassio/apps/core_ssh/changelog",
        ] {
            #expect(AppsRESTEndpoint.endpoint(path: path) == nil, "\(path)")
        }
    }
}
