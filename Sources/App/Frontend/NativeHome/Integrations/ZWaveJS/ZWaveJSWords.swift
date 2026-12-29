import HADashboardPanelsKit
import Shared

/// The frontend's words for a value of a fixed vocabulary.
enum ZWaveJSWords {
    /// `ui.panel.config.zwave_js.rf_regions.<region>`: a region the server has not reported yet,
    /// or one this version does not know, reads "Unknown".
    static func rfRegion(_ region: ZWaveJSRFRegion?) -> String {
        switch region {
        case .europe: FrontendStrings.uiPanelConfigZwaveJsRfRegionsEurope
        case .usa: FrontendStrings.uiPanelConfigZwaveJsRfRegionsUsa
        case .australiaNewZealand: FrontendStrings.uiPanelConfigZwaveJsRfRegionsAustraliaNewZealand
        case .hongKong: FrontendStrings.uiPanelConfigZwaveJsRfRegionsHongKong
        case .india: FrontendStrings.uiPanelConfigZwaveJsRfRegionsIndia
        case .israel: FrontendStrings.uiPanelConfigZwaveJsRfRegionsIsrael
        case .russia: FrontendStrings.uiPanelConfigZwaveJsRfRegionsRussia
        case .china: FrontendStrings.uiPanelConfigZwaveJsRfRegionsChina
        case .usaLongRange: FrontendStrings.uiPanelConfigZwaveJsRfRegionsUsaLongRange
        case .europeLongRange: FrontendStrings.uiPanelConfigZwaveJsRfRegionsEuropeLongRange
        case .japan: FrontendStrings.uiPanelConfigZwaveJsRfRegionsJapan
        case .korea: FrontendStrings.uiPanelConfigZwaveJsRfRegionsKorea
        case .defaultEU: FrontendStrings.uiPanelConfigZwaveJsRfRegionsDefaultEu
        case .unknown, nil: FrontendStrings.uiPanelConfigZwaveJsRfRegionsUnknown
        }
    }

    /// `ui.panel.config.zwave_js.security_classes.<class>.title`
    static func securityClass(_ securityClass: ZWaveJSSecurityClass) -> String {
        switch securityClass {
        case .none: FrontendStrings.uiPanelConfigZwaveJsSecurityClassesNoneTitle
        case .s2Unauthenticated: FrontendStrings.uiPanelConfigZwaveJsSecurityClassesS2UnauthenticatedTitle
        case .s2Authenticated: FrontendStrings.uiPanelConfigZwaveJsSecurityClassesS2AuthenticatedTitle
        case .s2AccessControl: FrontendStrings.uiPanelConfigZwaveJsSecurityClassesS2AccessControlTitle
        case .s0Legacy: FrontendStrings.uiPanelConfigZwaveJsSecurityClassesS0LegacyTitle
        case .temporary, .unknown: securityClass.name
        }
    }

    /// `ui.panel.config.zwave_js.dashboard.statistics.<figure>.label` and `.tooltip`.
    static func statistic(_ figure: ZWaveJSControllerStatistics.Figure) -> (label: String, tooltip: String) {
        switch figure {
        case .messagesTX: (
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsMessagesTxLabel,
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsMessagesTxTooltip
            )
        case .messagesRX: (
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsMessagesRxLabel,
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsMessagesRxTooltip
            )
        case .messagesDroppedTX: (
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedTxLabel,
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedTxTooltip
            )
        case .messagesDroppedRX: (
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedRxLabel,
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsMessagesDroppedRxTooltip
            )
        case .nak: (
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsNakLabel,
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsNakTooltip
            )
        case .can: (
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsCanLabel,
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsCanTooltip
            )
        case .timeoutACK: (
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsTimeoutAckLabel,
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsTimeoutAckTooltip
            )
        case .timeoutResponse: (
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsTimeoutResponseLabel,
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsTimeoutResponseTooltip
            )
        case .timeoutCallback: (
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsTimeoutCallbackLabel,
                FrontendStrings.uiPanelConfigZwaveJsDashboardStatisticsTimeoutCallbackTooltip
            )
        }
    }

    /// The title of a step of the dialog that adds a device
    /// (`ui.panel.config.zwave_js.add_node.<key>`, ``ZWaveJSAddNodeStage/titleKey``).
    static func addNodeTitle(for stage: ZWaveJSAddNodeStage) -> String {
        switch stage.titleKey {
        case "qr.scan_code": FrontendStrings.uiPanelConfigZwaveJsAddNodeQrScanCode
        case "qr.manual.title": FrontendStrings.uiPanelConfigZwaveJsAddNodeQrManualTitle
        case "qr.other_add_options": FrontendStrings.uiPanelConfigZwaveJsAddNodeQrOtherAddOptions
        case "searching_devices": FrontendStrings.uiPanelConfigZwaveJsAddNodeSearchingDevices
        case "specific_device.title": FrontendStrings.uiPanelConfigZwaveJsAddNodeSpecificDeviceTitle
        case "security_options": FrontendStrings.uiPanelConfigZwaveJsAddNodeSecurityOptions
        case "validate_dsk_pin.title": FrontendStrings.uiPanelConfigZwaveJsAddNodeValidateDskPinTitle
        case "configure_device.title": FrontendStrings.uiPanelConfigZwaveJsAddNodeConfigureDeviceTitle
        case "added_insecure.title": FrontendStrings.uiPanelConfigZwaveJsAddNodeAddedInsecureTitle
        case "grant_security_classes.title": FrontendStrings.uiPanelConfigZwaveJsAddNodeGrantSecurityClassesTitle
        case "add_device_failed": FrontendStrings.uiPanelConfigZwaveJsAddNodeAddDeviceFailed
        default: FrontendStrings.uiPanelConfigZwaveJsAddNodeTitle
        }
    }

    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.<reason>`
    static func lowSecurityReason(_ reason: Int) -> String? {
        switch reason {
        case 0: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason0
        case 1: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason1
        case 2: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason2
        case 3: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason3
        case 4: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason4
        case 5: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason5
        case 6: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason6
        case 7: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason7
        case 8: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason8
        case 9: L10n.NativeHome.Integrations.ZwaveJs.addNodeAddedInsecureLowSecurityReason9
        default: nil
        }
    }

    /// The name of the security strategy a search runs with, as the searching step writes it:
    /// S0, insecure, or the default.
    static func strategyName(_ strategy: ZWaveJSInclusionStrategy) -> String {
        switch strategy {
        case .securityS0: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyS0Label
        case .insecure: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyInsecureLabel
        default: FrontendStrings.uiPanelConfigZwaveJsAddNodeSelectStrategyDefaultLabel
        }
    }

    /// `ui.panel.config.zwave_js.device_info.<action>`, and the few the frontend words otherwise.
    static func deviceAction(_ action: ZWaveJSDeviceAction) -> String {
        switch action {
        case .addNode: FrontendStrings.uiPanelConfigZwaveJsCommonAddNode
        case .deviceConfig: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoDeviceConfig
        case .reinterview: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoReinterviewDevice
        case .refreshValues: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoRefreshValues
        case .rebuildRoutes: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoRebuildRoutes
        case .nodeStatistics: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoNodeStatistics
        case .manageCredentials: FrontendStrings.uiPanelConfigZwaveJsCredentialsManage
        case .updateFirmware: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoUpdateFirmware
        case .hardResetController: FrontendStrings.uiPanelConfigZwaveJsDeviceInfoHardResetController
        case .remove, .unprovision: FrontendStrings.uiCommonRemove
        }
    }

    /// `ui.panel.config.zwave_js.route_statistics.protocol.protocol_data_rate.<rate>`
    static func routeProtocol(_ rate: ZWaveJSProtocolDataRate) -> String {
        switch rate {
        case .zwave9k6: FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateZWave9k6
        case .zwave40k: FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateZWave40k
        case .zwave100k: FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateZWave100k
        case .longRange100k: FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsProtocolProtocolDataRateLongRange100k
        case .unknown: ""
        }
    }

    /// `ui.panel.config.zwave_js.route_statistics.data_rate.protocol_data_rate.<rate>`
    static func routeDataRate(_ rate: ZWaveJSProtocolDataRate) -> String {
        switch rate {
        case .zwave9k6: FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateZWave9k6
        case .zwave40k: FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateZWave40k
        case .zwave100k: FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateZWave100k
        case .longRange100k: FrontendStrings.uiPanelConfigZwaveJsRouteStatisticsDataRateProtocolDataRateLongRange100k
        case .unknown: ""
        }
    }
}
