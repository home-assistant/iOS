import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import Testing

/// What "Add integration" lists and what picking something in it opens or asks, by the rules of the
/// frontend's `dialog-add-integration` and `protocolIntegrationPicked`.
@Suite(.isolatedEnvironment)
@MainActor
struct AddIntegrationModelTests {
    private func model(
        components: [String] = [],
        entries: [(domain: String, isDisabled: Bool)] = [],
        discovered: [(domain: String, name: String)] = [],
        readsEntries: Bool = true,
        readsDescriptions: Bool = true
    ) async -> AddIntegrationModel {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(
            components: components,
            entries: entries,
            discovered: discovered,
            readsEntries: readsEntries,
            readsDescriptions: readsDescriptions
        )
        let deadline = Date().addingTimeInterval(30)
        while viewModel.discoveredFlowIds.count < discovered.count, Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        let model = AddIntegrationModel(host: viewModel)
        await model.load()
        return model
    }

    private func integration(_ domain: String, in model: AddIntegrationModel) throws -> IntegrationDescription {
        try #require(model.descriptions?.integration(domain))
    }

    // MARK: The list

    @Test func theProtocolsTheServerHasComeFirstInTheFrontendsOrder() async {
        let all = await model(components: ["matter", "hue", "zwave_js", "zha"])
        #expect(all.protocols == [.zha, .zwaveJS, .matter])
        let one = await model(components: ["matter"])
        #expect(one.protocols == [.matter])
        let none = await model()
        #expect(none.protocols.isEmpty)
    }

    @Test func theListHasWhatIsSetUpFromTheUIWithItsTranslatedName() async {
        let model = await model()
        #expect(model.offered.map(\.domain) == [
            "apple", "ikea", "matter", "hue", "raven", "sun", "sonoff_zigbee", "zwave_js", "zha",
        ])
        #expect(model.offered.first { $0.domain == "sun" }?.name == "Sol")
        #expect(!model.hasFailed)
    }

    @Test func aServerThatCannotBeAskedFails() async {
        let model = await model(readsDescriptions: false)
        #expect(model.hasFailed)
        #expect(model.descriptions == nil)
    }

    @Test func aBrandsPageHasTheDiscoveredDevicesOfItsIntegrations() async throws {
        let model = await model(discovered: [("apple_tv", "Bedroom"), ("hue", "Bridge")])
        #expect(model.discovered.count == 2)
        try #expect(model.discovered(for: integration("apple", in: model)).map(\.title) == ["Bedroom"])
        try #expect(model.discovered(for: integration("ikea", in: model)).isEmpty)
        let row = try #require(model.discovered.first { $0.flow.handler == "apple_tv" })
        #expect(model.integrationName(of: row) == "Apple TV")
        try #expect(model.isDiscovered(integration("hue", in: model)))
        try #expect(model.leadsToPage(integration("hue", in: model)))
        try #expect(!model.leadsToPage(integration("sun", in: model)))
    }

    // MARK: Protocols

    @Test(arguments: [
        (IntegrationProtocol.matter, AddIntegrationDestination.matter),
        (.zha, .zigbee),
        (.zwaveJS, .zwaveJS(entryId: "entry-zwave_js")),
    ])
    func aProtocolThatIsSetUpAddsADevice(
        added: IntegrationProtocol,
        destination: AddIntegrationDestination
    ) async {
        let model = await model(components: [added.rawValue], entries: [(added.rawValue, false)])
        let outcome = await model.addDevice(added)
        #expect(outcome == .open(destination))
    }

    @Test(arguments: [IntegrationProtocol.matter, .zha, .zwaveJS])
    func aProtocolThatIsNotSetUpIsAskedAboutFirst(added: IntegrationProtocol) async {
        // Its only entry is disabled, or the server did not load it.
        let disabled = await model(components: [added.rawValue], entries: [(added.rawValue, true)])
        let withDisabled = await disabled.addDevice(added)
        #expect(withDisabled == .ask(.protocolMissing(added, brand: nil)))
        let notLoaded = await model(entries: [(added.rawValue, false)])
        let withoutComponent = await notLoaded.addDevice(added, brand: "IKEA")
        #expect(withoutComponent == .ask(.protocolMissing(added, brand: "IKEA")))
        let goesOn = await notLoaded.goOn(with: .protocolMissing(added, brand: "IKEA"))
        #expect(goesOn == .open(.flow(.config(handler: added.rawValue))))
    }

    @Test func aServerThatDoesNotSayItsEntriesIsNotTakenForOneWithoutTheProtocol() async {
        let model = await model(components: ["matter"], readsEntries: false)
        let outcome = await model.addDevice(.matter)
        guard case .failed = outcome else {
            Issue.record("\(outcome)")
            return
        }
    }

    @Test func aLoadedProtocolOpensItsPageRatherThanItsFlow() async throws {
        let loaded = await model(components: ["matter"], entries: [("matter", false)])
        let matter = try integration("matter", in: loaded)
        let opened = await loaded.pick(matter)
        #expect(opened == .open(.page(matter)))
        let without = await model()
        let setUp = await without.pick(matter)
        #expect(setUp == .open(.flow(.config(handler: "matter"))))
    }

    // MARK: Picking

    @Test func anIntegrationIsSetUpUnlessItsDevicesWereDiscovered() async throws {
        let model = await model(discovered: [("hue", "Bridge")])
        let hue = try integration("hue", in: model)
        let withDevices = await model.pick(hue)
        #expect(withDevices == .open(.page(hue)))
        // On its page the set-up itself is picked.
        #expect(model.pickRow(hue) == .open(.flow(.config(handler: "hue"))))
        let apple = try integration("apple", in: model)
        let brand = await model.pick(apple)
        #expect(brand == .open(.page(apple)))
    }

    @Test func oneEntryIsEnoughForSome() async throws {
        let without = await model()
        let sun = try integration("sun", in: without)
        let first = await without.pick(sun)
        #expect(first == .open(.flow(.config(handler: "sun"))))
        let with = await model(entries: [("sun", false)])
        let second = await with.pick(sun)
        #expect(second == .ask(.alreadySetUp(sun)))
        let shown = await with.goOn(with: .alreadySetUp(sun))
        #expect(shown == .open(.address("/config/integrations/integration/sun")))
    }

    @Test func whatAnotherIntegrationSetsUpGoesOnWithThatOne() async throws {
        let model = await model(components: ["zha"], entries: [("zha", false)])
        let raven = try integration("raven", in: model)
        let hue = try integration("hue", in: model)
        let asked = await model.pick(raven)
        #expect(asked == .ask(.supportedBy(raven, supporter: hue)))
        let goesOn = await model.goOn(with: .supportedBy(raven, supporter: hue))
        #expect(goesOn == .open(.flow(.config(handler: "hue"))))
        // One a protocol sets up joins its network.
        let zha = try integration("zha", in: model)
        let sonoff = try integration("sonoff_zigbee", in: model)
        let joins = await model.goOn(with: .supportedBy(sonoff, supporter: zha))
        #expect(joins == .open(.zigbee))
    }

    @Test func whatIsSetUpInYAMLSaysSoAndLeadsToItsDocumentation() async throws {
        let model = await model()
        let commandLine = try integration("command_line", in: model)
        let asked = await model.pick(commandLine)
        #expect(asked == .ask(.yaml(commandLine)))
        #expect(model.pickRow(commandLine) == .ask(.yaml(commandLine)))
        let read = await model.goOn(with: .yaml(commandLine))
        let page = try #require(URL(string: "https://www.home-assistant.io/integrations/command_line"))
        #expect(read == .open(.documentation(page)))
        // Home Assistant has no page about a custom one.
        try #expect(AddIntegrationQuestion.yaml(integration("evcnet", in: model)).confirm == nil)
        #expect(AddIntegrationQuestion.yaml(commandLine).confirm != nil)
    }

    @Test func theCloudAndAHelperHavePagesOfTheirOwn() async throws {
        let model = await model(components: ["cloud"])
        let cloud = try await model.pick(integration("cloud", in: model))
        #expect(cloud == .open(.address("/config/cloud")))
        let template = try #require(model.descriptions?.helpers.first)
        let helper = await model.pick(template)
        #expect(helper == .open(.address("/config/helpers/add?domain=template")))
    }

    // MARK: What it opens on

    @Test func aPageThatNamesABrandOpensOnIt() async throws {
        let model = await model()
        let list = await model.opening(.all)
        #expect(list == nil)
        let discovered = await model.opening(.brand("_discovered"))
        #expect(discovered == .open(.discovered))
        let ikea = await model.opening(.brand("ikea"))
        try #expect(ikea == .open(.page(integration("ikea", in: model))))
        let unknown = await model.opening(.brand("made_up"))
        #expect(unknown == nil)
    }

    @Test func aDeviceOfAnIntegrationIsAddedThroughItsProtocolOrItsSetUp() async throws {
        let model = await model(
            components: ["matter"],
            entries: [("matter", false)],
            discovered: [("apple_tv", "Bedroom")]
        )
        let matter = await model.opening(.device(domain: "matter"))
        #expect(matter == .open(.matter))
        let hue = await model.opening(.device(domain: "hue"))
        #expect(hue == .open(.flow(.config(handler: "hue"))))
        let appleTV = await model.opening(.device(domain: "apple_tv"))
        try #expect(appleTV == .open(.page(integration("apple_tv", in: model))))
        let commandLine = await model.opening(.device(domain: "command_line"))
        try #expect(commandLine == .ask(.yaml(integration("command_line", in: model))))
        let unknown = await model.opening(.device(domain: "made_up"))
        #expect(unknown == .open(.flow(.config(handler: "made_up"))))
    }

    @Test func aLinkToAnIntegrationAsksBeforeItIsSetUp() async throws {
        let model = await model(entries: [("sun", false)])
        let hue = try integration("hue", in: model)
        let asked = await model.opening(.domain("hue"))
        #expect(asked == .ask(.new(hue)))
        let goesOn = await model.goOn(with: .new(hue))
        #expect(goesOn == .open(.flow(.config(handler: "hue"))))
        let sun = await model.opening(.domain("sun"))
        try #expect(sun == .ask(.alreadySetUp(integration("sun", in: model))))
        let raven = await model.opening(.domain("raven"))
        try #expect(raven == .ask(.supportedBy(integration("raven", in: model), supporter: hue)))
        let helper = await model.opening(.domain("template"))
        #expect(helper == .open(.address("/config/helpers/add?domain=template")))
        for domain in ["command_line", "made_up"] {
            let none = await model.opening(.domain(domain))
            #expect(none == .ask(.noSetUp), "\(domain)")
        }
        let nothing = await model.goOn(with: .noSetUp)
        #expect(nothing == .failed(nil))
    }
}
