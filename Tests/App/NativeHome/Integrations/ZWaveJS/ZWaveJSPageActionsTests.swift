#if os(iOS)
import HADashboardPanelsKit
@testable import HomeAssistant
import Shared
import SharedTesting
import SwiftUI
import Testing

/// What the Z-Wave pages check before they send it, and what they say when it does not work.
@Suite(.sharedState)
@MainActor
struct ZWaveJSPageActionsTests {
    private static let entry = DashboardZWaveJSPreviewFixtures.entryId
    private static let device = "zwave-5"
    private static let code =
        "900132782003515253545541424344453132333435212223242500100435301537022065520001000000300578"

    private func open(
        _ host: DashboardPanelsPreviewHost? = nil,
        @ViewBuilder _ page: (DashboardPanelsPreviewHost) -> some View
    ) -> IntegrationPageDriver {
        IntegrationPageDriver(host: host) { host in NavigationStack { page(host) } }
    }

    // MARK: A device's parameters

    private func openParameters() async -> IntegrationPageDriver {
        let page = open { ZWaveJSNodeConfigPage(host: $0, deviceId: Self.device) }
        await #expect(page.says("Power report interval"))
        return page
    }

    @Test func aNumberOutOfItsRangeIsNotSent() async {
        let page = await openParameters()
        defer { page.screen.close() }
        await page.screen.type("99999")
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetValue))
        await #expect(page.says(FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorNotInRange,
            ["min": "5", "max": "3600"]
        )))
        #expect(!page.requests.contains {
            if case .zwaveJS(.setConfigParameter) = $0 { true } else { false }
        })
    }

    @Test func whatIsNoNumberIsNotSent() async {
        let page = await openParameters()
        defer { page.screen.close() }
        await page.screen.type("abc")
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetValue))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorNotNumeric))
        await #expect(page.says(FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorRequired,
            ["entity": FrontendStrings.uiPanelConfigZwaveJsNodeConfigParameter]
        )))
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsNodeConfigGetValue))
        #expect(!page.requests.contains {
            if case .zwaveJS(.rawConfigParameter) = $0 { true } else { false }
        })
    }

    @Test func aNumberWithinItsRangeIsSentAndSaysWhatBecameOfIt() async {
        let page = await openParameters()
        defer { page.screen.close() }
        await page.screen.type("100")
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetValue))
        await #expect(page.screen.waitUntil {
            page.requests.contains {
                if case .zwaveJS(.setConfigParameter) = $0 { true } else { false }
            }
        })
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsNodeConfigSetParamQueued))
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsNodeConfigGetValue))
        await #expect(page.isAsked(.zwaveJS(.rawConfigParameter(deviceId: Self.device, property: 100))))
    }

    @Test func everyParameterIsOnlyResetOnceThatIsConfirmed() async {
        let page = await openParameters()
        defer { page.screen.close() }
        let reset = ZWaveJSConfigParameter.resetAllRequest(deviceId: Self.device)
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsNodeConfigResetToDefaultButtonLabel))
        await #expect(page.asks(FrontendStrings.uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogTitle))
        #expect(!page.requests.contains(.zwaveJS(reset)))
        await page.answer(with: FrontendStrings.uiPanelConfigZwaveJsNodeConfigResetToDefaultDialogReset)
        await #expect(page.isAsked(.zwaveJS(reset)))
    }

    // MARK: Adding a device

    private func openCode() async -> IntegrationPageDriver {
        let page = open { ZWaveJSAddNodeSheet(host: $0, entryId: Self.entry) }
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodQrCodeManual))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeQrManualText))
        return page
    }

    @Test func aCodeThatIsNoneIsSaid() async {
        let page = await openCode()
        defer { page.screen.close() }
        await page.screen.type("12")
        await #expect(page.tap(FrontendStrings.uiCommonNext))
        await #expect(page.says(FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsAddNodeQrInvalidCode,
            ["code": "12"]
        )))
    }

    @Test func aDeviceKnownByItsCodeIsWaitedForUntilItIsTurnedOn() async {
        let page = await openCode()
        defer { page.screen.close() }
        await page.screen.type(Self.code)
        await #expect(page.tap(FrontendStrings.uiCommonNext))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceDeviceName))
        await page.screen.type("Hall switch")
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceAddDevice))
        await #expect(page.screen.waitUntil {
            page.requests.contains {
                if case .zwaveJS(.provisionSmartStartNode) = $0 { true } else { false }
            }
        })
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeSpecificDeviceCloseDescription))
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeSpecificDeviceAddAnotherZWaveDevice))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectMethodSearchDevice))
    }

    @Test func aDevicesPinIsSentAndItsRefusalSaid() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.supportsSmartStart = false
        host.integrationsServer.zwaveJS.addNodeMessages = [
            ["event": "inclusion started", "secure": true],
            ["event": "validate dsk and enter pin", "dsk": "-54321-11111-22222"],
        ]
        let page = open(host) { ZWaveJSAddNodeSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeValidateDskPinText))
        await page.screen.type("12345")
        host.integrationsServer.refusal = DashboardPanelError(message: "Wrong PIN")
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceAddDevice))
        await #expect(page.isAsked(.zwaveJS(.validateDSKAndEnterPIN(entryId: Self.entry, pin: "12345"))))
        await #expect(page.says("Wrong PIN"))
    }

    @Test func aDeviceThatWasAddedInsecurelySaysWhy() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.zwaveJS.supportsSmartStart = false
        host.integrationsServer.zwaveJS.addNodeMessages = [
            ["event": "inclusion started", "secure": true],
            ["event": "node found", "node": ["node_id": 23]],
            ["event": "device registered", "device": ["id": "zwave-23", "name": "Smart Switch 7"]],
            [
                "event": "node added",
                "node": ["node_id": 23, "status": 4, "ready": false, "low_security": true, "low_security_reason": 6],
            ],
            ["event": "interview completed"],
        ]
        let page = open(host) { ZWaveJSAddNodeSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceDeviceName))
        await page.screen.type("Hall switch")
        await #expect(page.tap(FrontendStrings.uiCommonSave))
        await #expect(page.isAsked(.common(.updateDevice(
            deviceId: "zwave-23",
            nameByUser: "Hall switch",
            areaId: nil
        ))))
        await #expect(page.says(FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureTryAgainText))
        await #expect(page.says(ZWaveJSWords.lowSecurityReason(6) ?? "-"))
    }

    // MARK: The network

    @Test func eachOfSeveralNetworksIsCalledByItsName() async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.configEntries.append([
            "entry_id": "02ZWAVE", "domain": "zwave_js", "title": "Garden", "source": "user", "state": "loaded",
        ])
        let page = open(host) { ZWaveJSDashboardPage(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.says(FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsNetworkStatusOnlineNamed,
            ["name": "Z-Wave JS"]
        )))
    }

    @Test func aBackupTheServerDoesNotFinishIsSaid() async {
        let page = open { ZWaveJSDashboardPage(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupDownloadAction))
        await #expect(page.asks(FrontendStrings.uiPanelConfigZwaveJsDashboardNvmBackupBackupFailed))
    }

    @Test func aDeviceIsOnlyUnprovisionedOnceThatIsConfirmed() async {
        let page = open { ZWaveJSProvisionedPage(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        let count = page.host.integrationsServer.zwaveJS.provisioningEntries.count
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsProvisionedUnprovision))
        await #expect(page.asks(FrontendStrings.uiPanelConfigZwaveJsProvisionedConfirmUnprovisionTitle))
        #expect(page.host.integrationsServer.zwaveJS.provisioningEntries.count == count)
        await page.answer(with: FrontendStrings.uiPanelConfigZwaveJsProvisionedUnprovision)
        await #expect(page.screen.waitUntil {
            page.host.integrationsServer.zwaveJS.provisioningEntries.count == count - 1
        })
    }

    @Test func anotherLogLevelIsSetAndWrittenInTheLog() async {
        let page = open { ZWaveJSLogsPage(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.says("The node is asleep."))
        await #expect(page.choose("Debug"))
        await #expect(page.isAsked(.zwaveJS(.setLogLevel(entryId: Self.entry, level: .debug))))
        await #expect(page.says(FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsLogsLogLevelChanged,
            ["level": "Debug"]
        )))
    }

    @Test(arguments: [true, false])
    func removingADeviceSaysHowItEnded(works: Bool) async {
        let host = DashboardIntegrationsPreviewFixtures.host()
        if !works {
            host.integrationsServer.zwaveJS.removeNodeMessages = [
                ["event": "exclusion started"], ["event": "exclusion failed"],
            ]
        }
        let page = open(host) { ZWaveJSRemoveNodeSheet(host: $0, entryId: Self.entry) }
        defer { page.screen.close() }
        await #expect(page.tap(FrontendStrings.uiPanelConfigZwaveJsRemoveNodeStartExclusion))
        await #expect(page.says(works ? FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRemoveNodeExclusionFinished,
            ["id": "12"]
        ) : FrontendStrings.uiPanelConfigZwaveJsRemoveNodeExclusionFailed))
    }

    // MARK: Refusals

    private func says(
        _ text: String,
        @ViewBuilder _ page: (DashboardPanelsPreviewHost) -> some View
    ) async -> Bool {
        let host = DashboardIntegrationsPreviewFixtures.host()
        host.integrationsServer.refusal = DashboardPanelError(message: "Not allowed")
        let driver = open(host, page)
        defer { driver.screen.close() }
        return await driver.says(text)
    }

    @Test func aPageThatCouldNotReadWhatItShowsSaysSo() async {
        await #expect(says(FrontendStrings.uiPanelConfigZwaveJsNodeConfigErrorDeviceNotFound) {
            ZWaveJSNodeConfigPage(host: $0, deviceId: Self.device)
        })
        await #expect(says(FrontendStrings.uiPanelConfigZwaveJsProvisionedLoadFailed) {
            ZWaveJSProvisionedPage(host: $0, entryId: Self.entry)
        })
        await #expect(says(FrontendStrings.format(
            FrontendStrings.uiPanelConfigZwaveJsRefreshNodeValuesCapabilitiesFailed,
            ["error": "Not allowed"]
        )) {
            ZWaveJSRefreshNodeValuesSheet(host: $0, deviceId: Self.device)
        })
    }
}
#endif
