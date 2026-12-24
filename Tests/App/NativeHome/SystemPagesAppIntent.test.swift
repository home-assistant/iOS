import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The system's pages' App Intent sends only those pages' commands, and of the ones that could do
/// anything (the server's setup, the Supervisor's API, an action, a signed path) only what the
/// pages do with them.
struct SystemPagesAppIntentTests {
    @Test func everyRequestOfThePagesIsACommandTheIntentSends() throws {
        var commands: Set<DashboardServerCommand> = []
        for request in SystemPagesServerRequest.webSocketSamples {
            guard case let .webSocket(name) = request.call.transport else {
                continue
            }
            let command = try #require(DashboardServerCommand(rawValue: name), "\(name) is not in the vocabulary")
            let fields = try #require(request.sentFields, "\(request)")
            #expect(SystemPagesAppIntent.allows(command, fields: fields), "\(request.call.key) is refused")
            // A change is sent once: what the kit calls one, the vocabulary does too. Signing a
            // path changes nothing, and may be asked again.
            if command != .signPath {
                #expect(command.changesServer(fields: fields) == request.changesServer, "\(request.call.key)")
            }
            #expect(SystemPagesAppIntent.secretCommands.contains(command) == request.carriesBackupKey, "\(name)")
            commands.insert(command)
        }
        // And nothing is allowed that no page sends.
        #expect(commands == SystemPagesAppIntent.commands)
        #expect(SystemPagesAppIntent.commands.count == 48)
    }

    @Test(arguments: [
        DashboardServerCommand.changePassword, .fireEvent, .executeScript, .setFrontendUserData,
        .createLongLivedAccessToken, .deleteRefreshToken, .ingressSession, .deposeMFA, .createUser, .deleteUser,
        .adminChangePassword, .setAnalyticsPreferences, .removeDevice, .deleteArea,
    ])
    func anotherPagesCommandIsRefused(command: DashboardServerCommand) {
        #expect(!SystemPagesAppIntent.allows(command, fields: [:]))
    }

    @Test func ofTheServersSetupOnlyTheHomesInformationOrBothAddressesAreChanged() {
        let allows = { SystemPagesAppIntent.allows(.updateCoreConfiguration, fields: $0) }
        #expect(allows(["location_name": "Cabin"]))
        #expect(allows(["latitude": 52.1, "longitude": 4.3, "elevation": 3, "radius": 100, "unit_system": "metric"]))
        #expect(allows(["time_zone": "Europe/Amsterdam", "currency": "EUR", "country": "NL", "language": "nl"]))
        #expect(allows(["update_units": true, "unit_system": "us_customary"]))
        #expect(allows(["external_url": "https://example.org", "internal_url": NSNull()]))
        #expect(!allows(["external_url": "https://example.org"]))
        #expect(!allows(["external_url": "https://example.org", "internal_url": NSNull(), "location_name": "Cabin"]))
        #expect(!allows(["location_name": "Cabin", "allowlist_external_dirs": ["/"]]))
        #expect(!allows([:]))
        #expect(SystemPagesCoreConfigField.allCases.map(\.rawValue) == [
            "location_name", "latitude", "longitude", "elevation", "radius", "unit_system", "time_zone", "currency",
            "country", "language", "update_units", "external_url", "internal_url",
        ])
        #expect(SystemPagesCoreConfigField.allCases.filter(\.isAddress) == [.externalURL, .internalURL])
    }

    @Test func onlyThreeActionsArePerformed() {
        let allows = { SystemPagesAppIntent.allows(.callService, fields: $0) }
        #expect(SystemPagesAction.allCases.map(\.rawValue) == [
            "system_log.clear", "homeassistant.reload_all", "homeassistant.restart",
        ])
        #expect(allows(["domain": "system_log", "service": "clear"]))
        #expect(allows(["domain": "homeassistant", "service": "reload_all"]))
        #expect(allows(["domain": "homeassistant", "service": "restart"]))
        #expect(allows(["domain": "homeassistant", "service": "restart", "service_data": ["safe_mode": true]]))
        #expect(!allows(["domain": "homeassistant", "service": "restart", "service_data": ["force": true]]))
        #expect(!allows(["domain": "homeassistant", "service": "reload_all", "service_data": ["safe_mode": true]]))
        #expect(!allows(["domain": "homeassistant", "service": "stop"]))
        #expect(!allows(["domain": "light", "service": "turn_on"]))
        #expect(!allows(["domain": "homeassistant", "service": "restart", "target": ["entity_id": "all"]]))
        #expect(!allows(["domain": "homeassistant"]))
        #expect(!allows([:]))
        #expect(SystemPagesAction(fields: ["domain": "system_log", "service": "clear"]) == .clearSystemLog)
    }

    @Test func onlyTheSystemsTranslationsAreRead() {
        let allows = { SystemPagesAppIntent.allows(.translations, fields: $0) }
        #expect(SystemPagesTranslationCategory.allCases.map(\.rawValue) == ["system_health", "preview_features"])
        #expect(allows(["language": "en", "category": "system_health"]))
        #expect(allows(["language": "nl", "category": "preview_features"]))
        #expect(!allows(["language": "en", "category": "entity"]))
        #expect(!allows(["language": "en", "category": "system_health", "integration": ["hue"]]))
        #expect(!allows(["category": "system_health"]))
        #expect(!allows(["language": 1, "category": "system_health"]))
    }

    @Test func onlyTheMCPServersEntriesAreReadAndAnEntryIsOnlyEnabled() {
        #expect(SystemPagesAppIntent.allows(.configEntries, fields: ["domain": "mcp_server"]))
        #expect(!SystemPagesAppIntent.allows(.configEntries, fields: ["domain": "hue"]))
        #expect(!SystemPagesAppIntent.allows(.configEntries, fields: [:]))
        #expect(!SystemPagesAppIntent.allows(.configEntries, fields: ["domain": "mcp_server", "type_filter": ["hub"]]))
        let allows = { SystemPagesAppIntent.allows(.disableConfigEntry, fields: $0) }
        #expect(allows(["entry_id": "01JENTRY", "disabled_by": NSNull()]))
        #expect(!allows(["entry_id": "01JENTRY", "disabled_by": "user"]))
        #expect(!allows(["entry_id": "01JENTRY"]))
        #expect(!allows(["entry_id": "01JENTRY", "disabled_by": NSNull(), "other": 1]))
    }

    // MARK: - The Supervisor

    @Test func theSupervisorsEndpointsAreTheOnesThePagesReach() {
        #expect(SystemPagesSupervisorEndpoint.allCases.map(\.rawValue) == [
            "/addons", "/host/info", "/resolution/info", "/core/stats", "/supervisor/stats", "/network/info",
            "/network/interface/<name>/accesspoints", "/os/info", "/hardware/info", "/mounts", "/os/datadisk/list",
            "/host/reboot", "/host/shutdown", "/network/interface/<name>/update", "/host/options",
            "/mounts/<name>/reload", "/mounts/options", "/os/datadisk/move",
        ])
        #expect(SystemPagesSupervisorEndpoint.allCases.filter { $0.method == "post" } == [
            .reboot, .shutdown, .updateInterface, .hostOptions, .reloadMount, .mountOptions, .moveDataDisk,
        ])
        #expect(SystemPagesSupervisorEndpoint(path: "/network/interface/end0.100/update") == .updateInterface)
        #expect(SystemPagesSupervisorEndpoint(path: "/mounts/nas_media/reload") == .reloadMount)
        #expect(SystemPagesSupervisorEndpoint(path: "/core/stats") == .coreStats)
        #expect(SystemPagesSupervisorEndpoint.hostOptions.dataFields == ["hostname"])
        #expect(SystemPagesSupervisorEndpoint.mountOptions.dataFields == ["default_backup_mount"])
        #expect(SystemPagesSupervisorEndpoint.moveDataDisk.dataFields == ["device"])
        #expect(SystemPagesSupervisorEndpoint.updateInterface.dataFields == nil)
        #expect(SystemPagesSupervisorEndpoint.reboot.dataFields == [])
    }

    @Test(arguments: [
        "/addons/core_ssh/uninstall", "/host/reboot/now", "/network/interface/../info", "/network/interface//update",
        "/network/interface/wlan0/vlan/1", "/mounts/a/b/reload", "/supervisor/update", "/core/restart", "/store",
        "/backups/new/full", "host/info", "/mounts/./reload", "",
    ])
    func noOtherPartOfTheSupervisorIsReached(endpoint: String) {
        #expect(SystemPagesSupervisorEndpoint(path: endpoint) == nil)
        #expect(!SystemPagesAppIntent.allows(.supervisorAPI, fields: ["endpoint": endpoint, "method": "get"]))
        #expect(!SystemPagesAppIntent.allows(.supervisorAPI, fields: ["endpoint": endpoint, "method": "post"]))
    }

    @Test func anEndpointIsReachedWithItsOwnMethodAndData() {
        let allows = { SystemPagesAppIntent.allows(.supervisorAPI, fields: $0) }
        #expect(allows(["endpoint": "/host/info", "method": "get"]))
        #expect(allows(["endpoint": "/mounts", "method": "get", "timeout": NSNull()]))
        #expect(allows(["endpoint": "/host/reboot", "method": "post", "timeout": NSNull()]))
        #expect(allows(["endpoint": "/host/options", "method": "post", "data": ["hostname": "ha"]]))
        #expect(allows(["endpoint": "/os/datadisk/move", "method": "post", "data": ["device": "/dev/sda"]]))
        #expect(allows(["endpoint": "/network/interface/wlan0/update", "method": "post", "data": ["enabled": true]]))
        #expect(allows(["endpoint": "/mounts/options", "method": "post", "data": ["default_backup_mount": NSNull()]]))
        // Not with another method, more data than it takes, or anything beside the message's own.
        #expect(!allows(["endpoint": "/host/info", "method": "post"]))
        #expect(!allows(["endpoint": "/host/reboot", "method": "get"]))
        #expect(!allows(["endpoint": "/host/info", "method": "delete"]))
        #expect(!allows(["endpoint": "/host/info"]))
        #expect(!allows(["endpoint": "/host/info", "method": "get", "data": ["x": 1]]))
        #expect(!allows(["endpoint": "/host/reboot", "method": "post", "data": ["force": true]]))
        #expect(!allows(["endpoint": "/host/options", "method": "post"]))
        #expect(!allows(["endpoint": "/mounts/options", "method": "get"]))
        #expect(!allows(["endpoint": "/mounts/options", "method": "post", "data": ["mounts": []]]))
        #expect(!allows(["endpoint": "/host/options", "method": "post", "data": ["hostname": "ha", "x": 1]]))
        #expect(!allows(["endpoint": "/network/interface/wlan0/update", "method": "post"]))
        #expect(!allows(["endpoint": "/host/info", "method": "get", "session": "abc"]))
        #expect(!allows(["method": "get"]))
    }

    @Test func aPostToTheSupervisorIsAChangeAndAGetIsNot() {
        #expect(DashboardServerCommand.supervisorAPI.changesServer(fields: ["method": "post"]))
        #expect(DashboardServerCommand.supervisorAPI.changesServer(fields: ["method": "POST"]))
        #expect(!DashboardServerCommand.supervisorAPI.changesServer(fields: ["method": "get"]))
        #expect(!DashboardServerCommand.supervisorAPI.changesServer(fields: [:]))
        #expect(DashboardServerCommand.deleteBackup.changesServer(fields: [:]))
        #expect(!DashboardServerCommand.backupInfo.changesServer(fields: ["method": "post"]))
        let reboot = AppIntentServerAPI.request(
            for: .supervisorAPI,
            data: ["endpoint": "/host/reboot", "method": "post"]
        )
        #expect(!reboot.shouldRetry)
        let info = AppIntentServerAPI.request(for: .supervisorAPI, data: ["endpoint": "/host/info", "method": "get"])
        #expect(info.shouldRetry)
    }

    // MARK: - Signed paths

    @Test(arguments: [
        ("/api/backup/download/abc123?agent_id=backup.local", SystemPagesDownload.backup),
        ("/api/backup/download/abc123?agent_id=hassio.local&password=KEY-12&34 x", .backup),
        ("/api/error_log", .errorLog),
        ("/api/hassio/core/logs?lines=500", .supervisorLog),
        ("/api/hassio/addons/core_ssh/logs/boots/-1?lines=100", .supervisorLog),
    ])
    func aDownloadThePagesOfferIsSigned(path: String, download: SystemPagesDownload) {
        #expect(SystemPagesDownload(path: path) == download)
        #expect(SystemPagesAppIntent.allows(.signPath, fields: ["path": path]))
        #expect(SystemPagesAppIntent.allows(.signPath, fields: ["path": path, "expires": 30]))
    }

    @Test(arguments: [
        "/api/states", "/api/states/sensor.outside", "/api/backup/download/", "/api/backup/download/abc123",
        "/api/backup/download/abc123?password=KEY", "/api/backup/download/abc/../x?agent_id=backup.local",
        "/api/backup/download/abc123?agent_id=", "/api/backup/download/abc123?agent_id=backup.local&password=",
        "/api/backup/download/abc123?agent_id=backup.local&other=1", "/api/backup/upload?agent_id=backup.local",
        "/api/diagnostics/config_entry/01JENTRY", "/api/hassio/core/logs", "/api/hassio/backups/new/upload",
        "api/error_log", "/api/error_log#x", "/auth/token",
    ])
    func noOtherPathIsSigned(path: String) {
        #expect(SystemPagesDownload(path: path) == nil)
        #expect(!SystemPagesAppIntent.allows(.signPath, fields: ["path": path]))
    }

    @Test func aPathIsSignedAsTextWithNothingBesideItButHowLong() {
        let path = "/api/error_log"
        #expect(!SystemPagesAppIntent.allows(.signPath, fields: ["path": path, "other": 1]))
        #expect(!SystemPagesAppIntent.allows(.signPath, fields: ["path": 1]))
        #expect(!SystemPagesAppIntent.allows(.signPath, fields: [:]))
        #expect(SystemPagesDownload.allCases.map(\.rawValue) == ["backup", "error_log", "supervisor_log"])
    }

    @Test func theCommandsWithTheBackupsKeyAreKnown() {
        #expect(SystemPagesAppIntent.secretCommands == [
            .updateBackupConfig, .generateChosenBackup, .restoreBackup, .canDecryptBackupOnDownload, .signPath,
        ])
        #expect(SystemPagesAppIntent.secretCommands.isSubset(of: DashboardServerCommand.unloggedCommands))
    }
}
