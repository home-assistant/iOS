import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The registries' App Intent sends only the registries' pages' commands, changes only where the
/// home is of the server's own setup, and signs only a diagnostics download.
struct RegistriesAppIntentTests {
    @Test func everyRequestOfThePagesIsACommandTheIntentSends() throws {
        var commands: Set<DashboardServerCommand> = []
        for request in RegistriesServerRequest.webSocketSamples {
            let name = try #require(request.command)
            let command = try #require(DashboardServerCommand(rawValue: name), "\(name) is not in the vocabulary")
            let fields = try #require(
                request.data.jsonText?.data(using: .utf8)
                    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] }
            )
            #expect(RegistriesAppIntent.allows(command, fields: fields), "\(name) is refused")
            // A change is sent once: what the kit calls one, the vocabulary does too.
            #expect(command.changesServer == request.changesServer, "\(name)")
            #expect(RegistriesAppIntent.secretCommands.contains(command) == request.carriesSecret, "\(name)")
            commands.insert(command)
        }
        // And nothing is allowed that no page sends.
        #expect(commands == RegistriesAppIntent.commands)
        #expect(RegistriesAppIntent.commands.count == 95)
    }

    @Test(arguments: [
        DashboardServerCommand.changePassword, .fireEvent, .executeScript, .generateBackup, .setFrontendUserData,
        .createLongLivedAccessToken, .deleteRefreshToken, .supervisorAPI, .ingressSession, .deposeMFA,
        .ignoreConfigFlow, .setAnalyticsPreferences,
    ])
    func anotherPagesCommandIsRefused(command: DashboardServerCommand) {
        #expect(!RegistriesAppIntent.allows(command, fields: [:]))
    }

    @Test func ofTheServersSetupOnlyWhereTheHomeIsIsChanged() {
        let home: [String: Any] = ["latitude": 52.1, "longitude": 4.3, "radius": 100]
        #expect(RegistriesAppIntent.allows(.updateCoreConfiguration, fields: home))
        #expect(!RegistriesAppIntent.allows(.updateCoreConfiguration, fields: ["location_name": "Cabin"]))
        #expect(!RegistriesAppIntent.allows(.updateCoreConfiguration, fields: ["latitude": 52.1, "longitude": 4.3]))
        #expect(!RegistriesAppIntent.allows(
            .updateCoreConfiguration,
            fields: home.merging(["currency": "USD"]) { $1 }
        ))
        #expect(!RegistriesAppIntent.allows(.updateCoreConfiguration, fields: [:]))
        // The system pages' intent still changes the home's name alone.
        #expect(!SystemAppIntent.allows(.updateCoreConfiguration, fields: home))
        #expect(SystemAppIntent.allows(.updateCoreConfiguration, fields: ["location_name": "Cabin"]))
    }

    @Test(arguments: [
        "/api/diagnostics/config_entry/01JENTRY",
        "/api/diagnostics/config_entry/01JENTRY/device/dev_1-a",
    ])
    func aDiagnosticsDownloadIsSigned(path: String) {
        #expect(RegistriesAppIntent.allows(.signPath, fields: ["path": path]))
    }

    @Test(arguments: [
        "/api/states",
        "/api/diagnostics/config_entry/",
        "/api/diagnostics/config_entry/a/../../states",
        "/api/diagnostics/config_entry/a/device/",
        "/api/diagnostics/config_entry/a/entity/b",
        "/api/diagnostics/config_entry/a/device/b/c",
        "/api/diagnostics/config_entry/a?x=1",
        "/api/backup/download/abc",
        "api/diagnostics/config_entry/a",
    ])
    func noOtherPathIsSigned(path: String) {
        #expect(!RegistriesAppIntent.allows(.signPath, fields: ["path": path]))
    }

    @Test func aPathIsSignedAloneAndAsText() {
        let path = "/api/diagnostics/config_entry/a"
        #expect(!RegistriesAppIntent.allows(.signPath, fields: ["path": path, "expires": 99999]))
        #expect(!RegistriesAppIntent.allows(.signPath, fields: ["path": 1]))
        #expect(!RegistriesAppIntent.allows(.signPath, fields: [:]))
    }

    @Test func thePagesPathsOfDiagnosticsAreTheOnesSigned() {
        #expect(RegistriesAppIntent.isDiagnosticsPath(RegistriesServerRequest.diagnosticsPath(entryId: "e1")))
        #expect(RegistriesAppIntent.isDiagnosticsPath(
            RegistriesServerRequest.diagnosticsPath(entryId: "e1", deviceId: "d1")
        ))
    }

    @Test func theCommandsWithAPasswordOrASecretAreKnown() {
        #expect(RegistriesAppIntent.secretCommands == [
            .createCredentials, .adminChangePassword, .createApplicationCredential,
        ])
        // What the WebSocket sends of them is not logged either.
        #expect(RegistriesAppIntent.secretCommands.isSubset(of: DashboardServerCommand.unloggedCommands))
    }
}
