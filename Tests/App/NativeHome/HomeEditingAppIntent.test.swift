import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The App Intent of the editors around the home dashboard sends only their commands, each with
/// its own fields and no other, and saves only under the keys they save.
struct HomeEditingAppIntentTests {
    @Test func everyRequestOfTheEditorsIsACommandTheIntentSends() throws {
        var commands: Set<DashboardServerCommand> = []
        for request in HomeEditingServerRequest.samples {
            let name = request.command
            let command = try #require(DashboardServerCommand(rawValue: name), "\(name) is not in the vocabulary")
            let fields = try #require(request.sentFields, "\(request)")
            #expect(HomeEditingAppIntent.allows(command, fields: fields), "\(name) is refused")
            // A change is sent once: what the kit calls one, the vocabulary does too.
            #expect(command.changesServer == request.changesServer, "\(name)")
            #expect(!request.isDestructive)
            commands.insert(command)
        }
        // And nothing is allowed that no editor sends.
        #expect(commands == HomeEditingAppIntent.commands)
        #expect(HomeEditingAppIntent.commands.count == 5)
    }

    @Test func whatNoEditorSavesIsRefused() throws {
        for request in HomeEditingServerRequest.unsentSamples {
            let command = try #require(DashboardServerCommand(rawValue: request.command))
            let fields = try #require(request.sentFields)
            #expect(!HomeEditingAppIntent.allows(command, fields: fields), "\(request.command)")
        }
    }

    @Test(arguments: [
        DashboardServerCommand.setFrontendUserData, .frontendUserData, .updatePanel, .saveDashboardConfiguration,
        .callService, .updateCoreConfiguration, .deleteArea, .restoreBackup,
    ])
    func anotherPagesCommandIsRefused(command: DashboardServerCommand) {
        #expect(!HomeEditingAppIntent.allows(command, fields: [:]))
        #expect(!HomeEditingRequestField.allows(command, fields: [:]))
        #expect(HomeEditingRequestField.fields(of: command) == nil)
    }

    @Test func onlyWhatTheEditorsKeepIsReadAndSaved() {
        #expect(HomeEditingFrontendDataKey.allCases.map(\.rawValue) == ["home", "security", "core"])
        #expect(HomeEditingFrontendDataKey.readable == [.home, .security, .core])
        #expect(HomeEditingFrontendDataKey.writable == [.home, .security])
        #expect(HomeEditingRequestField.allCases.map(\.rawValue) == [
            "key", "value", "url_path", "force", "endpoint", "method",
        ])
        // The kit's keys are the app's.
        #expect(
            Set(HomeEditingSystemDataKey.allCases.map(\.rawValue))
                == Set(HomeEditingFrontendDataKey.readable.map(\.rawValue))
        )

        let allows = HomeEditingAppIntent.allows
        #expect(allows(.panels, [:]))
        #expect(!allows(.panels, ["key": "home"]))
        #expect(allows(.frontendSystemData, ["key": "home"]))
        #expect(allows(.frontendSystemData, ["key": "core"]))
        #expect(!allows(.frontendSystemData, ["key": "energy"]))
        #expect(!allows(.frontendSystemData, [:]))
        #expect(!allows(.frontendSystemData, ["key": "home", "value": [:]]))
        #expect(allows(.setFrontendSystemData, ["key": "home", "value": [:]]))
        #expect(allows(.setFrontendSystemData, ["key": "security", "value": ["hidden": ["lock.a"]]]))
        // What onboarding left, and the dashboard everyone opens on with it, is not theirs to save.
        #expect(!allows(.setFrontendSystemData, ["key": "core", "value": ["default_panel": "lovelace"]]))
        #expect(!allows(.setFrontendSystemData, ["key": "light", "value": [:]]))
        #expect(!allows(.setFrontendSystemData, ["key": "home"]))
        #expect(!allows(.setFrontendSystemData, ["key": "home", "value": NSNull()]))
        #expect(!allows(.setFrontendSystemData, ["key": "home", "value": "favorite_entities"]))
        #expect(!allows(.setFrontendSystemData, ["key": 1, "value": [:]]))
        #expect(!allows(.setFrontendSystemData, ["key": "home", "value": [:], "user_id": "abc"]))
    }

    /// Of the Supervisor's API, only which apps have a page is read, and nothing is asked of it.
    @Test func onlyThePagesAShortcutCanLeadToAreRead() {
        let allows = HomeEditingAppIntent.allows
        #expect(allows(.dashboardConfiguration, ["url_path": "my-home", "force": false]))
        #expect(allows(.dashboardConfiguration, ["url_path": NSNull(), "force": false]))
        #expect(!allows(.dashboardConfiguration, ["url_path": "my-home"]))
        #expect(!allows(.dashboardConfiguration, ["url_path": "my-home", "force": false, "config": [:]]))
        #expect(allows(.supervisorAPI, ["endpoint": "/ingress/panels", "method": "get"]))
        #expect(!allows(.supervisorAPI, ["endpoint": "/ingress/panels", "method": "post"]))
        #expect(!allows(.supervisorAPI, ["endpoint": "/addons", "method": "get"]))
        #expect(!allows(.supervisorAPI, ["endpoint": "/ingress/panels", "method": "get", "data": [:]]))
        #expect(!allows(.supervisorAPI, [:]))
    }

    @Test func itIsHidden() {
        #expect(!HomeEditingAppIntent.isDiscoverable)
    }

    /// Refused before a server is looked for: a command the app does not know, one of another
    /// page's, and fields that are not an object.
    @Test(arguments: [
        ("nonsense", "{}"), ("config/area_registry/delete", "{}"), ("get_panels", "[]"),
    ])
    func whatIsNoRequestOfTheEditorsIsRefused(command: String, dataJSON: String) async {
        let intent = HomeEditingAppIntent()
        intent.serverId = "server"
        intent.command = command
        intent.dataJSON = dataJSON
        await #expect(throws: ShortcutAppIntentError.self) {
            _ = try await intent.perform()
        }
    }
}
