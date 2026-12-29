import Foundation
import HADashboardKit
@testable import HomeAssistant
@testable import Shared
import Testing

/// The voice assistants' App Intent sends only their pages' and Home Assistant Cloud's commands, writes a
/// pipeline whole and nothing beside it, and is given nothing that signs anybody in to Cloud.
struct VoiceAppIntentTests {
    private static func fields(of request: VoiceServerRequest) -> [String: Any]? {
        request.sentFields as? [String: Any]
    }

    @Test func everyRequestOfThePagesIsACommandTheIntentSends() throws {
        var commands: Set<DashboardServerCommand> = []
        for request in VoiceServerRequest.webSocketSamples {
            let name = try #require(request.command)
            let command = try #require(DashboardServerCommand(rawValue: name), "\(name) is not in the vocabulary")
            let fields = try #require(Self.fields(of: request))
            #expect(VoiceAppIntent.allows(command, fields: fields), "\(name) is refused")
            // A change is sent once: what the kit calls one, the vocabulary does too.
            #expect(command.changesServer == request.changesServer, "\(name)")
            commands.insert(command)
        }
        // And nothing is allowed that no page sends.
        #expect(commands == VoiceAppIntent.commands)
        #expect(VoiceAppIntent.commands.count == 32)
    }

    @Test func noRequestTheDrawnPagesDoNotSendIsAllowed() {
        for request in VoiceServerRequest.notSentSamples {
            guard let name = request.command, let command = DashboardServerCommand(rawValue: name) else {
                // Not a command of the vocabulary at all, or one sent over REST.
                continue
            }
            #expect(!VoiceAppIntent.allows(command, fields: Self.fields(of: request) ?? [:]), "\(name)")
        }
    }

    @Test(arguments: [
        DashboardServerCommand.changePassword, .fireEvent, .generateBackup, .setFrontendUserData,
        .createLongLivedAccessToken, .deleteRefreshToken, .supervisorAPI, .updateCoreConfiguration, .createUser,
        .deleteArea, .removeDevice, .signPath, .updateEntityRegistryEntry, .callService, .executeScript,
        .entityRegistryEntry,
    ])
    func anotherPagesCommandIsRefused(command: DashboardServerCommand) {
        #expect(!VoiceAppIntent.allows(command, fields: [:]))
    }

    /// Every command of Home Assistant Cloud's is this intent's, and none is the sign-in, which is posted.
    @Test func cloudsCommandsAreSentFromHereAndNoneSignsIn() {
        let cloud = Set(DashboardServerCommand.allCases.filter { $0.rawValue.hasPrefix("cloud/") })
        #expect(cloud.count == 12)
        #expect(cloud.isSubset(of: VoiceAppIntent.commands))
        let paths = CloudAccountEndpoint.allCases.map(\.rawValue)
        #expect(cloud.allSatisfy { !paths.contains($0.rawValue) })
        let reading: Set<DashboardServerCommand> = [.cloudStatus, .cloudSubscription, .cloudTextToSpeechInfo]
        #expect(cloud.filter { !$0.changesServer } == reading)
    }

    /// A secret given to a command that has no field for it is not sent.
    @Test func noCommandTakesAPassword() {
        for command in VoiceAppIntent.commands where command.changesServer {
            var fields = Dictionary(uniqueKeysWithValues: (VoiceAppIntent.fields(of: command) ?? []).map { ($0, "a") })
            fields["password"] = "s3cret"
            #expect(!VoiceAppIntent.allows(command, fields: fields), "\(command.rawValue)")
        }
    }

    @Test func cloudsPreferencesAreSentOneOrMoreAtATimeAndNoOther() {
        #expect(VoiceAppIntent.allows(.updateCloudPreferences, fields: ["alexa_enabled": true]))
        #expect(VoiceAppIntent.allows(.updateCloudPreferences, fields: ["google_secure_devices_pin": NSNull()]))
        #expect(!VoiceAppIntent.allows(.updateCloudPreferences, fields: [:]))
        #expect(!VoiceAppIntent.allows(.updateCloudPreferences, fields: ["alexa_enabled": true, "cloudhooks": [:]]))
        // The names are the kit's own, all of them.
        let names = (VoiceServerRequest.fullPreferences.value.anyValue as? [String: Any])?.keys
        #expect(names.map(Set.init) == VoiceAppIntent.cloudPreferenceFields)
    }

    @Test func aCloudhookIsNamedAndTheRestIsSentWithNothing() {
        for command in [DashboardServerCommand.createCloudhook, .deleteCloudhook] {
            #expect(VoiceAppIntent.allows(command, fields: ["webhook_id": "w1"]))
            #expect(!VoiceAppIntent.allows(command, fields: [:]))
            #expect(!VoiceAppIntent.allows(command, fields: ["webhook_id": "w1", "extra": 1]))
        }
        for command in [
            DashboardServerCommand.connectCloudRemote, .disconnectCloudRemote, .removeCloudData,
            .attemptCloudAutoLogin, .resendCloudAutoLoginConfirmation, .cancelCloudAutoLogin,
        ] {
            #expect(VoiceAppIntent.allows(command, fields: [:]))
            #expect(!VoiceAppIntent.allows(command, fields: ["extra": 1]), "\(command.rawValue)")
        }
    }

    @Test func aPipelineIsWrittenWhole() throws {
        let created = try #require(Self.fields(of: .createPipeline(VoiceServerRequest.sparseDraft)))
        #expect(VoiceAppIntent.allows(.createAssistPipeline, fields: created))
        // What the pipeline does without is said, as `null`.
        #expect(created.count == 12)
        #expect(created["wake_word_id"] is NSNull)
        #expect(created["stt_engine"] is NSNull)

        var short = created
        short["tts_voice"] = nil
        #expect(!VoiceAppIntent.allows(.createAssistPipeline, fields: short))
        var long = created
        long["pipeline_id"] = "01hz"
        #expect(!VoiceAppIntent.allows(.createAssistPipeline, fields: long))
        #expect(VoiceAppIntent.allows(.updateAssistPipeline, fields: long))
        // A change says which pipeline it is of.
        #expect(!VoiceAppIntent.allows(.updateAssistPipeline, fields: created))
        long["id"] = "01hz"
        #expect(!VoiceAppIntent.allows(.updateAssistPipeline, fields: long))
    }

    @Test func aPipelineIsDeletedAndPreferredByItsIdAlone() {
        for command in [DashboardServerCommand.deleteAssistPipeline, .setPreferredAssistPipeline] {
            #expect(VoiceAppIntent.allows(command, fields: ["pipeline_id": "01hz"]))
            #expect(!VoiceAppIntent.allows(command, fields: [:]))
            #expect(!VoiceAppIntent.allows(command, fields: ["pipeline_id": "01hz", "name": "Kitchen"]))
        }
    }

    @Test func entitiesAreExposedWithNothingBeside() {
        let fields: [String: Any] = ["assistants": ["conversation"], "entity_ids": ["light.a"], "should_expose": true]
        #expect(VoiceAppIntent.allows(.exposeEntity, fields: fields))
        #expect(!VoiceAppIntent.allows(.exposeEntity, fields: ["assistants": ["conversation"]]))
        #expect(!VoiceAppIntent.allows(.exposeEntity, fields: fields.merging(["extra": 1]) { $1 }))
        #expect(VoiceAppIntent.allows(
            .setExposesNewEntities,
            fields: ["assistant": "conversation", "expose_new": true]
        ))
        #expect(!VoiceAppIntent.allows(.setExposesNewEntities, fields: ["assistant": "conversation"]))
    }

    @Test func aPipelinesFieldsAreNamedAsTheServerNamesThem() {
        #expect(AssistPipelineField.allCases.map(\.rawValue) == [
            "name", "language", "conversation_engine", "conversation_language", "prefer_local_intents",
            "stt_engine", "stt_language", "tts_engine", "tts_language", "tts_voice", "wake_word_entity",
            "wake_word_id",
        ])
        #expect(AssistPipelineField.pipelineId == "pipeline_id")
        #expect(AssistPipelineField.names.count == 12)
        #expect(VoiceAppIntent.exposeFields == ["assistants", "entity_ids", "should_expose"])
        #expect(VoiceAppIntent.exposeNewFields == ["assistant", "expose_new"])
    }

    /// Every command that changes something has its fields said, so none is sent with others.
    @Test func everyChangeHasItsFields() {
        for command in VoiceAppIntent.commands {
            #expect((VoiceAppIntent.fields(of: command) != nil) == command.changesServer, "\(command.rawValue)")
        }
    }
}
