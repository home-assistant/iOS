#if os(iOS)
import HADashboardPanelsKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing

/// The Z-Wave dialogs, from what they offer to how they end.
@Suite(.sharedState)
@MainActor
struct ZWaveJSSheetActionsTests {
    private static let entry = DashboardZWaveJSPreviewFixtures.entryId
    private static let device = "zwave-5"

    private func open(
        _ host: DashboardPanelsPreviewHost? = nil,
        @ViewBuilder _ sheet: (DashboardPanelsPreviewHost) -> some View
    ) -> IntegrationPageDriver {
        IntegrationPageDriver(host: host) { host in NavigationStack { sheet(host) } }
    }

    // MARK: The network's routes

    @Test func theNetworksRoutesAreRebuiltAndCounted() async {
        let page = open { ZWaveJSRebuildNetworkRoutesSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesStartRebuildingRoutes))
        await #expect(page.isAsked(.zwaveJS(.beginRebuildingRoutes(entryId: Self.entry))))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesRebuildingRoutesComplete))
    }

    @Test func rebuildingTheRoutesCanBeStopped() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.rebuildRoutesMessages = []
        let page = open(host) { ZWaveJSRebuildNetworkRoutesSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesStartRebuildingRoutes))
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesStopRebuildingRoutes))
        await #expect(page.isAsked(.zwaveJS(.stopRebuildingRoutes(entryId: Self.entry))))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesRebuildingRoutesCancelled))
    }

    @Test func routesTheServerDoesNotRebuildAreSaid() async {
        let page = open { ZWaveJSRebuildNetworkRoutesSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesStartRebuildingRoutes))
        page.host.integrationsServer.refusal = DashboardPanelError(message: "Busy")
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesStartRebuildingRoutes))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsRebuildNetworkRoutesRebuildingRoutesFailed))
    }

    // MARK: A device

    @Test(arguments: [true, false])
    func aDevicesRoutesAreRebuilt(isRefused: Bool) async {
        let page = open { ZWaveJSRebuildNodeRoutesSheet(host: $0, deviceId: Self.device) }
        defer { page.screen.close() }
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesTrafficWarning))
        page.host.integrationsServer.refusal = isRefused ? DashboardPanelError(message: "Busy") : nil
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesStartRebuildingRoutes))
        await #expect(page.isAsked(.zwaveJS(.rebuildNodeRoutes(deviceId: Self.device))))
        let name = page.host.context.hass.devices[Self.device]?.displayName ?? ""
        await #expect(page.says(isRefused ? "Busy" : FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRebuildNodeRoutesRebuildingRoutesComplete,
            ["device": name]
        )))
    }

    @Test(arguments: [true, false])
    func aDevicesValuesAreAskedForAgain(isRefused: Bool) async {
        let page = open { ZWaveJSRefreshNodeValuesSheet(host: $0, deviceId: Self.device) }
        defer { page.screen.close() }
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesBatteryDeviceWarning))
        page.host.integrationsServer.refusal = isRefused ? DashboardPanelError(message: "Asleep") : nil
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesStartRefresh))
        await #expect(page.isAsked(.zwaveJS(.refreshNodeValues(deviceId: Self.device))))
        let name = page.host.context.hass.devices[Self.device]?.displayName ?? ""
        await #expect(page.says(isRefused ? "Asleep" : FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesRefreshRequested,
            ["device": name]
        )))
    }

    @Test func aDeviceIsInterviewedAgain() async {
        let page = open { ZWaveJSReinterviewNodeSheet(host: $0, deviceId: Self.device) }
        defer { page.screen.close() }
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsReinterviewNodeStartReinterview))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsReinterviewNodeInterviewComplete))
    }

    // MARK: The controller

    @Test func theControllerIsOnlyResetOnceThatIsConfirmed() async {
        let page = open { ZWaveJSHardResetControllerSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        let question = FrontendStrings.uiPanelConfigZwaveJsHardResetControllerConfirmation
        await #expect(page.tap(FrontendStrings.uiCommonContinue))
        await #expect(page.asks(question))
        #expect(!page.requests.contains(.zwaveJS(.hardResetController(entryId: Self.entry))))
        await page.answer(with: FrontendStrings.uiCommonContinue)
        await #expect(page.isAsked(.zwaveJS(.hardResetController(entryId: Self.entry))))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsHardResetControllerDoneBody))
    }

    // MARK: Adding a device

    /// What the dialog says as the controller tells how far it is.
    @Test(arguments: [
        ("pin", FrontendStrings.uiPanelConfigZwaveJsAddNodeValidateDskPinText),
        ("failed", FrontendStrings.uiPanelConfigZwaveJsAddNodeInclusionFailed),
        ("started", FrontendStrings.uiPanelConfigZwaveJsAddNodeFollowDeviceInstructions),
    ])
    func addingADeviceFollowsTheController(step: String, text: String) async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.supportsSmartStart = false
        let started: HADashboardValue = ["event": "inclusion started", "secure": true]
        let next: [String: HADashboardValue] = [
            "pin": ["event": "validate dsk and enter pin", "dsk": "-54321-11111-22222"],
            "failed": ["event": "inclusion failed"],
        ]
        host.integrationsServer.zwaveJS.addNodeMessages = [started] + [next[step]].compactMap { $0 }
        let page = open(host) { ZWaveJSAddNodeSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.says(text))
    }

    @Test func aDeviceIsSearchedForWithTheSecurityThatIsChosen() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.addNodeMessages = [["event": "inclusion started", "secure": true]]
        let page = open(host) { ZWaveJSAddNodeSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodSearchDevice))
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSecurityOptions))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyS0Description))
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyS0Label))
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodSearchDevice))
        await #expect(page.says(FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyInclusionStrategy,
            ["strategy": FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyS0Label]
        )))
    }

    /// Without a choice of the user's, the server is granted what the device asks for at once.
    @Test func whatADeviceAsksForIsOnlyShownOnceASecurityWasChosen() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.addNodeMessages = [
            ["event": "inclusion started", "secure": true],
            [
                "event": "grant security classes",
                "requested_grant": ["securityClasses": [0, 1, 2, 7], "clientSideAuth": false],
            ],
        ]
        let page = open(host) { ZWaveJSAddNodeSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        func grants() -> Int {
            page.requests.filter {
                if case .zwaveJS(.grantSecurityClasses) = $0 { true } else { false }
            }.count
        }
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodSearchDevice))
        await #expect(page.screen.waitUntil { grants() == 1 })
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSecurityOptions))
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyDefaultLabel))
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodSearchDevice))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeGrantSecurityClassesDescription))
        #expect(grants() == 1)
        await #expect(page.tap(FrontendStrings.uiCommonSubmit))
        await #expect(page.screen.waitUntil { grants() == 2 })
    }

    @Test func aCodeLeadsToTheDevicesNameAndArea() async {
        let page = open { ZWaveJSAddNodeSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeManual))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeQrManualText))
        await page.screen
            .type("900132782003515253545541424344453132333435212223242500100435301537022065520001000000300578")
        await #expect(page.tap(FrontendStrings.uiCommonNext))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceDeviceName))
    }

    // MARK: Words

    @Test func everyFigureOfTheControllerHasANameAndAnExplanation() {
        let words = ZWaveJSControllerStatistics.Figure.allCases.map(ZWaveJSWords.statistic)
        #expect(words.allSatisfy { !$0.label.isEmpty && !$0.tooltip.isEmpty })
        #expect(Set(words.map(\.label)).count == words.count)
    }

    @Test func aReasonForLowSecurityIsOnlySaidWhenThereIsOne() {
        let reasons = (0 ... 9).compactMap(ZWaveJSWords.lowSecurityReason)
        #expect(Set(reasons).count == 10)
        #expect(ZWaveJSWords.lowSecurityReason(10) == nil)
    }

    @Test func theStrategiesAreCalledWhatTheFrontendCallsThem() {
        #expect(ZWaveJSWords.strategyName(.insecure) == "Insecure")
        #expect(
            ZWaveJSWords.strategyName(.securityS0) == FrontendStrings
                .uiPanelConfigZwaveJsAddNodeSelectStrategyS0Label
        )
        #expect(
            ZWaveJSWords.strategyName(.default) == FrontendStrings
                .uiPanelConfigZwaveJsAddNodeSelectStrategyDefaultLabel
        )
    }
}
#endif
