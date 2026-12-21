@testable import HomeAssistant
@testable import Shared
import Testing

/// The system pages' App Intent sends only their commands, and reads the Supervisor only where
/// the pages read it.
struct SystemAppIntentTests {
    @Test(arguments: SystemAppIntent.commands.filter { ![.supervisorAPI, .updateCoreConfiguration].contains($0) })
    func aSystemCommandIsAllowed(command: DashboardServerCommand) {
        #expect(SystemAppIntent.allows(command, fields: [:]))
    }

    @Test(arguments: [
        DashboardServerCommand.changePassword, .removeEntityRegistryEntry, .ingressSession, .deposeMFA,
        .createLongLivedAccessToken, .setFrontendUserData,
    ])
    func anotherPagesCommandIsRefused(command: DashboardServerCommand) {
        #expect(!SystemAppIntent.allows(command, fields: [:]))
    }

    @Test func theSupervisorIsOnlyRead() {
        #expect(SystemAppIntent.allows(.supervisorAPI, fields: ["endpoint": "/host/info", "method": "get"]))
        #expect(SystemAppIntent.allows(.supervisorAPI, fields: ["endpoint": "/os/info", "method": "get"]))
        #expect(!SystemAppIntent.allows(.supervisorAPI, fields: ["endpoint": "/host/reboot", "method": "post"]))
        #expect(!SystemAppIntent.allows(.supervisorAPI, fields: ["endpoint": "/host/info", "method": "post"]))
        #expect(!SystemAppIntent.allows(.supervisorAPI, fields: [:]))
    }

    @Test func onlyTheHomesNameIsChanged() {
        #expect(SystemAppIntent.allows(.updateCoreConfiguration, fields: ["location_name": "Cabin"]))
        #expect(!SystemAppIntent.allows(.updateCoreConfiguration, fields: ["latitude": 1]))
        #expect(!SystemAppIntent.allows(
            .updateCoreConfiguration,
            fields: ["location_name": "Cabin", "currency": "USD"]
        ))
    }

    @Test func theSupervisorsPartsAreTheKits() {
        #expect(SystemAppIntent.supervisorEndpoints == Set(SupervisorEndpoint.allCases.map(\.rawValue)))
    }
}
