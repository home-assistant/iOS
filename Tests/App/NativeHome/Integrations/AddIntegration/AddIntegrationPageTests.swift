#if os(iOS)
import Foundation
import HADashboardPanelsKit
@testable import HomeAssistant
@testable import Shared
import SharedTesting
import SwiftUI
import Testing

/// "Add integration" driven as a person does: what its rows open, ask and say.
///
/// `.sharedState`: the pages read the server from the shared `Current` the stub server is installed in.
@Suite(.sharedState)
@MainActor
struct AddIntegrationPageTests {
    /// Keeps the addresses a page opens in the browser.
    private final class OpenedURLs {
        var urls: [URL] = []
    }

    private func show(
        _ viewModel: NativeHomeViewModel,
        start: DashboardAddIntegrationStart = .all,
        opened: OpenedURLs = OpenedURLs()
    ) async -> SwiftUIScreenDriver {
        await inScene(
            AddIntegrationPage(host: viewModel, start: start)
                .modifier(viewModel.surroundings())
                .environment(\.openURL, OpenURLAction { url in
                    opened.urls.append(url)
                    return .handled
                })
        )
    }

    /// In a window of the app's scene: SwiftUI does not keep one without a scene up to date, and a list
    /// that takes a spinner's place stays empty there.
    private func inScene(_ view: some View) async -> SwiftUIScreenDriver {
        let driver = SwiftUIScreenDriver(view)
        driver.window.windowScene = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        // Animations are over at once, so that the next tap does not land in the middle of one.
        driver.window.layer.speed = 100
        await driver.settle()
        return driver
    }

    /// Waits for an element that starts with `label`: a row's label goes on with what is under its name.
    private func tap(_ label: String, in driver: SwiftUIScreenDriver) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while Date() < deadline {
            let labels = await driver.accessibilityLabels()
            if let found = labels.first(where: { $0 == label || $0.hasPrefix(label + ",") }) {
                return await driver.tapButton(titled: found)
            }
        }
        return false
    }

    private func says(_ text: String, in driver: SwiftUIScreenDriver, for seconds: TimeInterval = 30) async -> Bool {
        let deadline = Date().addingTimeInterval(seconds)
        while Date() < deadline {
            if await driver.accessibilityLabels().contains(where: { $0.contains(text) }) {
                return true
            }
        }
        return false
    }

    @Test func theProtocolsAreAboveEveryBrand() async throws {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(
            components: ["matter", "zha", "zwave_js"],
            discovered: [("hue", "Bridge")]
        )
        let driver = await show(viewModel)
        defer { driver.close() }
        await #expect(says("Add Matter device", in: driver))
        await #expect(says("Discovered", in: driver))
        // The discovered devices and the three protocols, then the brands.
        #expect(driver.rowCount(inSection: 0) == 4)
        #expect(driver.rowCount(inSection: 1) == 9)
        viewModel.stop()
    }

    @Test(arguments: [
        ("matter", "Add Matter device", "Add Matter device"),
        ("zha", "Add Zigbee device", "Add device"),
    ])
    func aProtocolThatIsSetUpOpensWhatAddsItsDevice(domain: String, row: String, title: String) async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(components: [domain], entries: [(domain, false)])
        let driver = await show(viewModel)
        defer { driver.close() }
        await #expect(tap(row, in: driver))
        await #expect(driver.waitUntil { driver.depth == 2 && driver.topTitle == title })
        #expect(driver.alert == nil)
        viewModel.stop()
    }

    @Test func aProtocolThatIsNotSetUpAsksFromItsRowAndThenSetsItUp() async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(
            components: ["matter"],
            entries: [("matter", true)]
        )
        let driver = await show(viewModel)
        defer { driver.close() }
        await #expect(tap("Add Matter device", in: driver))
        await #expect(driver.waitUntil { driver.alert?.title == "Matter is not set up" })
        #expect(driver.depth == 1)
        await driver.tapAlertButton("Proceed")
        await #expect(driver.waitUntil { driver.depth == 2 })
        viewModel.stop()
    }

    @Test func aQuestionThatLeadsToAnotherHasItOnAPage() async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel()
        let driver = await show(viewModel)
        defer { driver.close() }
        await #expect(tap("Sonoff Zigbee", in: driver))
        await #expect(driver.waitUntil { driver.alert?.title == "Sonoff Zigbee" })
        await driver.tapAlertButton("OK")
        // On a page, and its set-up on one over it.
        await #expect(says("Zigbee is not set up", in: driver))
        #expect(driver.depth == 2)
        await #expect(tap("Proceed", in: driver))
        await #expect(driver.waitUntil { driver.topTitle != "Add integration" })
        #expect(driver.depth == 3)
        viewModel.stop()
    }

    @Test func aBrandsStandardsAskWithTheBrandsName() async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel()
        let driver = await show(viewModel)
        defer { driver.close() }
        await #expect(tap("IKEA", in: driver))
        await #expect(driver.waitUntil { driver.topTitle == "IKEA" })
        await #expect(says("What type of device is it?", in: driver))
        await #expect(tap("Add Zigbee device", in: driver))
        await #expect(driver.waitUntil { driver.alert?.message?.contains("To add a IKEA device") == true })
        viewModel.stop()
    }

    @Test func aServerThatDoesNotAnswerIsSaidFromTheRow() async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(components: ["matter"], readsEntries: false)
        let driver = await show(viewModel)
        defer { driver.close() }
        await #expect(tap("Add Matter device", in: driver))
        await #expect(driver.waitUntil { driver.alert != nil })
        #expect(driver.alert?.title != "Matter is not set up")
        #expect(driver.depth == 1)
        viewModel.stop()
    }

    @Test func aSearchFindsBrandsIntegrationsAndHelpers() async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(components: ["matter"])
        let driver = await show(viewModel)
        defer { driver.close() }
        await #expect(says("All brands", in: driver))
        await driver.search("apple")
        await #expect(says("Brands", in: driver))
        await #expect(says("Apple iTunes, Apple TV", in: driver))
        // The brand, and the integrations in it; nothing of the list before the search.
        #expect(driver.list?.numberOfSections == 2)
        #expect(driver.rowCount(inSection: 0) == 1)
        #expect(driver.rowCount(inSection: 1) == 2)
        await driver.search("a")
        await #expect(says("Show", in: driver))
        await driver.search("nothing like it")
        await #expect(says("No results for “nothing like it”", in: driver))
        viewModel.stop()
    }

    @Test func whatIsSetUpInYAMLOpensItsDocumentation() async {
        let opened = OpenedURLs()
        let (viewModel, _) = await AddIntegrationStubServer.viewModel()
        let driver = await show(viewModel, opened: opened)
        defer { driver.close() }
        await #expect(says("All brands", in: driver))
        await driver.search("command")
        await #expect(tap("Command Line", in: driver))
        await #expect(driver.waitUntil { driver.alert != nil })
        await driver.tapAlertButton("Open documentation")
        await #expect(driver.waitUntil { !opened.urls.isEmpty })
        #expect(opened.urls.map(\.absoluteString) == ["https://www.home-assistant.io/integrations/command_line"])
        viewModel.stop()
    }

    @Test func theDiscoveredDevicesOfAnIntegrationShareARow() async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(
            discovered: [("hue", "Bridge"), ("hue", "Second bridge"), ("apple_tv", "Bedroom")]
        )
        let driver = await show(viewModel)
        defer { driver.close() }
        await #expect(tap("Discovered", in: driver))
        await #expect(driver.waitUntil { driver.topTitle == "Discovered" })
        await #expect(says("2 devices", in: driver))
        // The whole label: the list under the page has a row of the same name.
        await #expect(tap("Philips Hue, 2 devices", in: driver))
        await #expect(driver.waitUntil { driver.topTitle == "Philips Hue" })
        await #expect(tap("Second bridge", in: driver))
        await #expect(driver.waitUntil { driver.depth == 4 })
        viewModel.stop()
    }

    @Test func aPageThatNamesAnIntegrationOpensOnIt() async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(
            components: ["matter"],
            entries: [("matter", false)]
        )
        let matter = await show(viewModel, start: .device(domain: "matter"))
        await #expect(says("Is your device already added to another Matter controller?", in: matter))
        #expect(matter.depth == 1)
        matter.close()
        let ikea = await show(viewModel, start: .brand("ikea"))
        await #expect(ikea.waitUntil { ikea.topTitle == "IKEA" })
        await #expect(says("What type of device is it?", in: ikea))
        ikea.close()
        viewModel.stop()
    }

    @Test func aLinkAsksOnAPageOfItsOwnAndGoesOnOverIt() async {
        let opened = OpenedURLs()
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(discovered: [("hue", "Bridge")])
        _ = await waitForDiscovered(viewModel)
        let driver = await show(viewModel, start: .domain("hue"), opened: opened)
        defer { driver.close() }
        await #expect(says("Do you want to set up Philips Hue?", in: driver))
        await #expect(tap("OK", in: driver))
        // Its discovered device is shown rather than its set-up.
        await #expect(driver.waitUntil { driver.topTitle == "Philips Hue" })
        await #expect(says("Set up another instance of Philips Hue", in: driver))
        // Over the question, which the back button leads to.
        #expect(driver.depth == 2)
        await driver.pop()
        await #expect(says("Do you want to set up Philips Hue?", in: driver))
        viewModel.stop()
    }

    @Test func aPageForAProtocolSaysWhenTheServerDoesNotAnswer() async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(components: ["matter"], readsEntries: false)
        let driver = await show(viewModel, start: .device(domain: "matter"))
        defer { driver.close() }
        await #expect(driver.waitUntil { driver.topTitle == "Add integration" })
        #expect(driver.alert == nil)
        await #expect(!says("Is your device already added", in: driver, for: 1))
        viewModel.stop()
    }

    @Test func aLinkToWhatIsSetUpInYAMLOpensItsDocumentation() async {
        let opened = OpenedURLs()
        let (viewModel, _) = await AddIntegrationStubServer.viewModel()
        let driver = await show(viewModel, start: .device(domain: "command_line"), opened: opened)
        defer { driver.close() }
        await #expect(tap("Open documentation", in: driver))
        await #expect(driver.waitUntil { !opened.urls.isEmpty })
        // The page stays, to come back to.
        await #expect(says("This integration cannot be added from the UI", in: driver))
        viewModel.stop()
    }

    @Test func aServerThatCannotBeAskedIsSaidInPlaceOfTheList() async {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(readsDescriptions: false)
        let driver = await show(viewModel)
        defer { driver.close() }
        await #expect(says(L10n.NativeHome.Flow.failed, in: driver))
        viewModel.stop()
    }

    /// The fixture host's sun is set up without a question: its flow is done at once.
    @Test func aSetUpThatIsDoneIsToldAndOneThatIsLeftClosesNothing() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        var ended: [DataEntryFlowStepType?] = []
        let driver = await inScene(
            AddIntegrationPage(host: host, start: .device(domain: "sun")) { ended.append($0?.type) }
                .environmentObject(host.context)
        )
        defer { driver.close() }
        await #expect(tap("Finish", in: driver))
        await #expect(driver.waitUntil { !ended.isEmpty })
        #expect(ended == [.createEntry])
    }

    /// The settings' pages open the app's page, for what they are about.
    @Test func theSettingsPagesAreGivenThePage() async throws {
        let (viewModel, _) = await AddIntegrationStubServer.viewModel(
            components: ["matter"],
            entries: [("matter", false)]
        )
        let page = try #require(NativeSettingsPage(address: "/config/integrations/dashboard/add?brand=ikea"))
        let driver = await inScene(
            NativeSettingsPageView(viewModel: viewModel, page: page).modifier(viewModel.surroundings())
        )
        defer { driver.close() }
        await #expect(driver.waitUntil { driver.topTitle == "IKEA" })
        viewModel.stop()
    }

    private func waitForDiscovered(_ viewModel: NativeHomeViewModel) async -> Bool {
        let deadline = Date().addingTimeInterval(30)
        while viewModel.discoveredFlowIds.isEmpty, Date() < deadline {
            try? await Task.sleep(for: .milliseconds(10))
        }
        return !viewModel.discoveredFlowIds.isEmpty
    }
}
#endif
