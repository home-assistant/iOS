import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI
import Testing

// swiftformat:disable hoistAwait hoistTry

/// What the automation and script editors do with the server, without their views.
@MainActor
struct DashboardAutomationEditorModelTests {
    /// A server that answers from the fixtures, remembers what it was asked and can refuse to save.
    private final class Server {
        var requests: [AutomationsServerRequest] = []
        var saveFailure: String?

        func answer(_ request: AutomationsServerRequest) -> Result<HADashboardValue, DashboardPanelError> {
            requests.append(request)
            if case .save = request, let saveFailure {
                return .failure(DashboardPanelError(message: saveFailure))
            }
            return DashboardAutomationsPreviewFixtures.answer(request)
        }
    }

    private func model(
        _ kind: ConfigAutomationKind,
        _ source: DashboardEditorSource,
        server: Server
    ) -> DashboardAutomationEditorModel {
        let model = DashboardAutomationEditorModel(kind: kind, source: source) { server.answer($0) }
        model.now = { Date(timeIntervalSince1970: 1_800_000_000) }
        return model
    }

    /// An automation written in YAML with an id has an entity, and nothing under its id in the
    /// file the editors write: it is shown from its entity, read-only, under its own name.
    @Test func aStoredIdTheServerHasNoFileConfigurationOfIsShownFromItsEntityReadOnly() async {
        var requests: [AutomationsServerRequest] = []
        let model = DashboardAutomationEditorModel(kind: .automation, source: .stored(id: "agent_morning")) { request in
            requests.append(request)
            switch request {
            case .config:
                return .failure(DashboardPanelError(message: "Resource not found"))
            case .stateConfig:
                return .success(["config": ["id": "agent_morning", "alias": "Morning lights", "triggers": []]])
            default:
                return .success(.object([:]))
            }
        }
        model.entityIdOfStored = { $0 == "agent_morning" ? "automation.morning_lights" : nil }
        await model.load()
        #expect(model.phase == .loaded)
        #expect(model.isReadOnly)
        #expect(!model.isDirty)
        #expect(model.config.alias == "Morning lights")
        #expect(model.id == "agent_morning")
        #expect(Array(requests.prefix(2)) == [
            .config(kind: .automation, id: "agent_morning"),
            .stateConfig(domain: .automation, entityId: "automation.morning_lights"),
        ])
        #expect(model.entityId(in: DashboardContext()) == "automation.morning_lights")
        // Read-only: nothing is saved, and it cannot be deleted from here.
        #expect(await model.save() == false)
        #expect(!requests.contains { if case .save = $0 { true } else { false } })
    }

    @Test func aStoredIdWithNoEntityEitherSaysWhatTheServerSaid() async {
        var requests: [AutomationsServerRequest] = []
        let model = DashboardAutomationEditorModel(kind: .script, source: .stored(id: "gone")) { request in
            requests.append(request)
            return .failure(DashboardPanelError(message: "Resource not found"))
        }
        await model.load()
        #expect(model.phase == .failed("Resource not found"))
        #expect(requests == [.config(kind: .script, id: "gone")])
        // An entity whose configuration the server would not give either.
        model.entityIdOfStored = { _ in "script.gone" }
        await model.load()
        #expect(model.phase == .failed("Resource not found"))
        #expect(requests.last == .stateConfig(domain: .script, entityId: "script.gone"))
    }

    @Test func aStoredAutomationIsReadCheckedAndNotDirty() async {
        let server = Server()
        let model = model(.automation, .stored(id: "1700000000001"), server: server)
        #expect(model.phase == .loading)
        await model.load()
        #expect(model.phase == .loaded)
        #expect(model.config.value == DashboardEditorPreviewFixtures.morningLights)
        #expect(!model.isDirty)
        #expect(!model.isReadOnly)
        #expect(model.problems.isEmpty)
        #expect(server.requests == [
            .config(kind: .automation, id: "1700000000001"),
            model.config.validationRequest,
        ])
    }

    @Test func savingSendsTheWholeConfigurationWithWhatWasNotUnderstood() async {
        let server = Server()
        let model = model(.automation, .stored(id: "1700000000001"), server: server)
        await model.load()
        model.config.alias = "Morning"
        #expect(model.isDirty)
        #expect(await model.save())
        var expected = DashboardEditorPreviewFixtures.morningLights.objectValue ?? [:]
        expected["alias"] = "Morning"
        #expect(server.requests.last == .save(kind: .automation, id: "1700000000001", config: .object(expected)))
        // The integration's own trigger, which has no form, went back as it came.
        #expect(expected["triggers"]?.arrayValue?.last == [
            "trigger": "light.turned_on", "target": ["entity_id": "light.floor_lamp"], "options": ["behavior": "each"],
        ])
        #expect(!model.isDirty)
        #expect(model.error == nil)
    }

    @Test func aRefusedSaveSaysWhyAndStaysDirty() async {
        let server = Server()
        server.saveFailure = "Message malformed: required key not provided @ data['actions']"
        let model = model(.automation, .stored(id: "1700000000001"), server: server)
        await model.load()
        model.config[list: "actions"] = []
        #expect(await model.save() == false)
        #expect(model.error == "Message malformed: required key not provided @ data['actions']")
        #expect(model.isDirty)
        server.saveFailure = nil
        #expect(await model.save())
        #expect(model.error == nil)
    }

    @Test func aNewAutomationIsSavedUnderTheTime() async {
        let server = Server()
        let model = model(.automation, .new(initial: nil, add: nil), server: server)
        await model.load()
        #expect(model.phase == .loaded)
        // Nothing to save until something is changed.
        #expect(!model.isDirty)
        #expect(model.id == nil)
        #expect(server.requests.isEmpty)
        model.config.alias = "Night"
        #expect(model.isDirty)
        #expect(await model.save())
        #expect(model.id == "1800000000000")
        #expect(server.requests == [.save(kind: .automation, id: "1800000000000", config: [
            "alias": "Night", "description": "", "mode": "single", "triggers": [], "conditions": [], "actions": [],
        ])])
        #expect(!model.isDirty)
    }

    @Test func aNewScriptIsSavedUnderItsNameAsAnObjectIdNothingHas() async {
        let server = Server()
        let model = model(.script, .new(initial: nil, add: nil), server: server)
        model.isScriptIdTaken = { $0 == "good_night" }
        await model.load()
        model.config.alias = "Good Night!"
        #expect(model.newId() == "good_night_2")
        #expect(await model.save())
        #expect(model.id == "good_night_2")
        #expect(server.requests == [
            .save(kind: .script, id: "good_night_2", config: ["alias": "Good Night!", "sequence": []]),
        ])
        #expect(DashboardAutomationEditorModel.slug("Café  au lait ☕ 2") == "cafe_au_lait_2")
        #expect(DashboardAutomationEditorModel.slug("☕") == "")
    }

    @Test func aCopyStartsFromTheOtherWithoutItsIdOrName() async {
        let server = Server()
        let original = AutomationEditorConfig(kind: .automation, value: DashboardEditorPreviewFixtures.morningLights)
        let model = model(.automation, .new(initial: original.duplicate(), add: nil), server: server)
        await model.load()
        #expect(model.config.id == nil)
        #expect(model.config.alias == nil)
        #expect(model.config[list: "triggers"] == original[list: "triggers"])
        #expect(model.id == nil)
        #expect(model.isDirty)
    }

    @Test func aConditionsShorthandIsWrittenOutOnlyOnceItsFormChangesIt() {
        var stored: HADashboardValue = ["or": [["condition": "sun", "after": "sunset"]], "alias": "Dark"]
        let binding = DashboardAutomationBindings.condition(Binding(get: { stored }, set: { stored = $0 }))
        #expect(binding.wrappedValue == [
            "condition": "or", "conditions": [["condition": "sun", "after": "sunset"]], "alias": "Dark",
        ])
        #expect(stored["or"] != nil)
        let nested = DashboardAutomationBindings.list(binding, "conditions")
        #expect(nested.wrappedValue.count == 1)
        nested.wrappedValue.append(["condition": "template", "value_template": "{{ true }}"])
        #expect(stored == [
            "condition": "or", "alias": "Dark",
            "conditions": [
                ["condition": "sun", "after": "sunset"],
                ["condition": "template", "value_template": "{{ true }}"],
            ],
        ])

        var template: HADashboardValue = "{{ is_state('light.a', 'on') }}"
        let written = DashboardAutomationBindings.condition(Binding(get: { template }, set: { template = $0 }))
        #expect(written.wrappedValue["value_template"] == "{{ is_state('light.a', 'on') }}")
        #expect(template == "{{ is_state('light.a', 'on') }}")
    }

    @Test func aFormWritesOnlyWhatItChanged() {
        var stored: HADashboardValue = ["trigger": "state", "entity_id": ["light.a"], "for": "00:05:00", "made_up": [1]]
        let form = DashboardAutomationBindings.form(Binding(get: { stored }, set: { stored = $0 }))
        #expect(form.wrappedValue["for"] == ["hours": 0, "minutes": 5, "seconds": 0])
        var data = form.wrappedValue
        data["to"] = "on"
        form.wrappedValue = data
        #expect(stored == [
            "trigger": "state", "entity_id": ["light.a"], "for": "00:05:00", "made_up": [1], "to": "on",
        ])
        let field = DashboardAutomationBindings.field(Binding(get: { stored }, set: { stored = $0 }), "to")
        field.wrappedValue = nil
        #expect(stored["to"] == nil)
        var list: [HADashboardValue] = [stored]
        let element = DashboardAutomationBindings.element(Binding(get: { list }, set: { list = $0 }), at: 3)
        #expect(element.wrappedValue == .null)
        element.wrappedValue = "ignored"
        #expect(list == [stored])
    }

    @Test func anAutomationWrittenElsewhereIsReadOnly() async {
        let server = Server()
        let model = model(.automation, .readOnly(entityId: "automation.leave_home"), server: server)
        await model.load()
        #expect(model.phase == .loaded)
        #expect(model.isReadOnly)
        #expect(!model.isDirty)
        #expect(server.requests.first == .stateConfig(domain: .automation, entityId: "automation.leave_home"))
        #expect(await model.save() == false)
        #expect(!server.requests.contains { $0.changesServer })
    }

    @Test func whatTheServerDoesNotHaveFailsToLoad() async {
        let server = Server()
        let model = model(.automation, .stored(id: "missing"), server: server)
        await model.load()
        #expect(model.phase == .failed("Resource not found"))
    }

    @Test func theFrontendsEditorOpensOnTheSameAutomation() async {
        let server = Server()
        let stored = model(.automation, .stored(id: "1700000000001"), server: server)
        #expect(stored.webAddress == "/config/automation/edit/1700000000001")
        let elsewhere = model(.automation, .readOnly(entityId: "automation.leave_home"), server: server)
        #expect(elsewhere.webAddress == "/config/automation/show/automation.leave_home")
        let new = model(.automation, .new(initial: nil, add: nil), server: server)
        #expect(new.webAddress == "/config/automation/edit/new")
        await new.load()
        new.config.alias = "Night"
        #expect(await new.save())
        #expect(new.webAddress == "/config/automation/edit/1800000000000")
    }

    @Test func reloadingStartsOverFromWhatTheServerHas() async {
        let server = Server()
        let model = model(.automation, .new(initial: nil, add: nil), server: server)
        await model.load()
        model.config.alias = "Never saved"
        model.error = "Refused"
        // The frontend's editor saved the new one under an id of its own.
        await model.reload(.stored(id: "1700000000001"))
        #expect(model.phase == .loaded)
        #expect(model.id == "1700000000001")
        #expect(model.config.value == DashboardEditorPreviewFixtures.morningLights)
        #expect(!model.isDirty)
        #expect(model.error == nil)

        await model.reload(.readOnly(entityId: "automation.leave_home"))
        #expect(model.id == nil)
        #expect(model.isReadOnly)

        await model.reload(.new(initial: nil, add: nil))
        #expect(!model.isReadOnly)
        #expect(!model.isDirty)
        #expect(model.webAddress == "/config/automation/edit/new")
    }

    @Test func thePagesOfAnAutomationSayWhatTheNativeEditorOpensOn() {
        #expect(DashboardEditorSource(automation: .automationEditor(id: "17")) == .stored(id: "17"))
        #expect(DashboardEditorSource(automation: .automationTrace(id: "17", runId: "2")) == .stored(id: "17"))
        #expect(DashboardEditorSource(automation: .automationEditor(id: nil)) == .new(initial: nil, add: nil))
        #expect(
            DashboardEditorSource(automation: .automationShow(entityId: "automation.a"))
                == .readOnly(entityId: "automation.a")
        )
        #expect(DashboardEditorSource(automation: .scriptEditor(id: "a")) == nil)
        #expect(DashboardEditorSource(automation: .blueprints) == nil)
    }

    @Test func aHostWithoutAWebViewHasTheNativeEditorOnly() {
        let host = DashboardPanelsPreviewHost(context: DashboardContext())
        #expect(!host.offersWebAutomationEditor)
    }

    @Test func deletingAsksTheServerOnce() async {
        let server = Server()
        let model = model(.script, .stored(id: "goodnight"), server: server)
        await model.load()
        #expect(await model.delete())
        #expect(model.isDeleted)
        #expect(server.requests.last == .delete(kind: .script, id: "goodnight"))
        let unsaved = self.model(.script, .new(initial: nil, add: nil), server: server)
        await unsaved.load()
        #expect(await unsaved.delete() == false)
    }

    @Test func aBlueprintsAutomationReadsItsBlueprintsAndCanBeTakenControlOf() async {
        let server = Server()
        let model = model(.automation, .stored(id: "1700000000003"), server: server)
        await model.load()
        #expect(model.config.blueprint?.path == "homeassistant/motion_light.yaml")
        #expect(server.requests.contains(.blueprints(domain: .automation)))
        #expect(model.blueprint?.path == "homeassistant/motion_light.yaml")
        #expect(model.problems.isEmpty)

        await model.takeControl()
        #expect(server.requests.last == .substituteBlueprint(
            domain: .automation,
            path: "homeassistant/motion_light.yaml",
            input: ["motion_entity": "binary_sensor.motion", "light_target": ["entity_id": "light.ceiling"]]
        ))
        if model.blueprintConfig != nil {
            // The preview keeps the automation's own id and name, and is not saved by itself.
            #expect(model.isReadOnly)
            #expect(model.config.blueprint == nil)
            #expect(model.config.id == "1700000000003")
            #expect(model.config.alias == "Low battery alert")
            model.cancelTakeControl()
            #expect(model.config.blueprint?.path == "homeassistant/motion_light.yaml")
            #expect(!model.isReadOnly)
            await model.takeControl()
            model.confirmTakeControl()
            #expect(!model.isReadOnly)
            #expect(model.isDirty)
            #expect(model.config.blueprint == nil)
        } else {
            #expect(model.error != nil)
        }
    }
}
