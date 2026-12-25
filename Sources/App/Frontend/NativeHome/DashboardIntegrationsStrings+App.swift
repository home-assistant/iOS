import HADashboardPanelsKit
import Shared

private typealias Words = L10n.NativeHome.Integrations.Common

extension DashboardIntegrationsStrings {
    /// The connectivity list's and the integrations' panels' words in the user's language, from the
    /// app's translations, each protocol's among them. They are read once: there are over a
    /// thousand, and every page drawn asks for them.
    @MainActor static let app: DashboardIntegrationsStrings = translated()

    @MainActor
    private static func translated() -> DashboardIntegrationsStrings {
        let strings = DashboardIntegrationsStrings()
        strings.connectivityTitle = FrontendStrings.uiPanelConfigDashboardConnectivityMain
        strings.connectivityDescription = FrontendStrings.uiPanelConfigDashboardConnectivitySecondary
        strings.pageTitle = { value in
            switch value {
            case .matter: FrontendStrings.uiPanelConfigDashboardMatterMain
            case .zha: FrontendStrings.uiPanelConfigDashboardZhaMain
            case .zwaveJS: FrontendStrings.uiPanelConfigDashboardZwaveJsMain
            case .knx: FrontendStrings.uiPanelConfigDashboardKnxMain
            case .lorawan: FrontendStrings.uiPanelConfigDashboardLorawanMain
            case .mqtt: FrontendStrings.uiPanelConfigDashboardMqttMain
            case .thread: FrontendStrings.uiPanelConfigDashboardThreadMain
            case .bluetooth: FrontendStrings.uiPanelConfigDashboardBluetoothMain
            case .serial: FrontendStrings.uiPanelConfigDashboardSerialMain
            case .modbus: FrontendStrings.uiPanelConfigDashboardModbusMain
            case .infrared: FrontendStrings.uiPanelConfigDashboardInfraredMain
            case .radioFrequency: FrontendStrings.uiPanelConfigDashboardRadioFrequencyMain
            case .insteon: FrontendStrings.uiPanelConfigDashboardInsteonMain
            case .tags: FrontendStrings.uiPanelConfigDashboardTagsMain
            }
        }
        strings.pageDescription = { value in
            switch value {
            case .matter: FrontendStrings.uiPanelConfigDashboardMatterSecondary
            case .zha: FrontendStrings.uiPanelConfigDashboardZhaSecondary
            case .zwaveJS: FrontendStrings.uiPanelConfigDashboardZwaveJsSecondary
            case .knx: FrontendStrings.uiPanelConfigDashboardKnxSecondary
            case .lorawan: FrontendStrings.uiPanelConfigDashboardLorawanSecondary
            case .mqtt: FrontendStrings.uiPanelConfigDashboardMqttSecondary
            case .thread: FrontendStrings.uiPanelConfigDashboardThreadSecondary
            case .bluetooth: FrontendStrings.uiPanelConfigDashboardBluetoothSecondary
            case .serial: FrontendStrings.uiPanelConfigDashboardSerialSecondary
            case .modbus: FrontendStrings.uiPanelConfigDashboardModbusSecondary
            case .infrared: FrontendStrings.uiPanelConfigDashboardInfraredSecondary
            case .radioFrequency: FrontendStrings.uiPanelConfigDashboardRadioFrequencySecondary
            case .insteon: FrontendStrings.uiPanelConfigDashboardInsteonSecondary
            case .tags: FrontendStrings.uiPanelConfigDashboardTagsSecondary
            }
        }
        strings.failedToLoad = Words.failedToLoad
        strings.yes = FrontendStrings.uiCommonYes
        strings.no = FrontendStrings.uiCommonNo
        strings.save = FrontendStrings.uiCommonSave
        strings.delete = FrontendStrings.uiCommonDelete
        strings.remove = FrontendStrings.uiCommonRemove
        strings.refresh = FrontendStrings.uiCommonRefresh
        strings.continueLabel = FrontendStrings.uiCommonContinue
        strings.back = FrontendStrings.uiCommonBack
        strings.next = FrontendStrings.uiCommonNext
        strings.done = FrontendStrings.uiPanelConfigCloudAccountOnboardingDone
        strings.copy = FrontendStrings.uiCommonCopy
        strings.unknown = FrontendStrings.stateDefaultUnknown
        strings.search = FrontendStrings.uiComponentsDataTableSearch
        strings.name = FrontendStrings.uiCommonName
        strings.menu = FrontendStrings.uiCommonMenu
        strings.submit = FrontendStrings.uiCommonSubmit
        strings.and = FrontendStrings.uiCommonAnd
        strings.integrationPageOpenConfigPanel = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsIntegrationPageOpenConfigPanel,
            ["name": $0]
        ) }
        strings.integrationPageAddDevice = FrontendStrings.uiPanelConfigIntegrationsIntegrationPageAddDevice
        strings.configFlowMissingTitle = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowMissingZwaveZigbeeTitle,
            ["integration": $0]
        ) }
        strings.configFlowMissingZwaveZigbee = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowMissingZwaveZigbee,
            ["brand": $0, "supported_hardware_link": $1, "integration": $2]
        ) }
        strings.configFlowMissingMatter = { FrontendStrings.format(
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowMissingMatter,
            ["brand": $0, "integration": $1, "supported_hardware_link": $2]
        ) }
        strings.configFlowSupportedHardware = FrontendStrings.uiPanelConfigIntegrationsConfigFlowSupportedHardware
        strings.configFlowProceed = FrontendStrings.uiPanelConfigIntegrationsConfigFlowProceed
        strings.zha = .app
        strings.zwaveJS = .app
        strings.matter = .app
        strings.thread = .app
        strings.bluetooth = .app
        strings.mqtt = .app
        strings.infrared = .app
        strings.radioFrequency = .app
        strings.modbus = .app
        return strings
    }
}
