import Foundation
import HADashboardPanelsKit

/// The words the Z-Wave pages look up by a value of a fixed vocabulary.
extension DashboardZWaveJSStrings {
    /// `ui.panel.config.zwave_js.rf_regions.<region>`: a region the server has not reported yet,
    /// or one this version does not know, reads "Unknown".
    func rfRegion(_ region: ZWaveJSRFRegion?) -> String {
        switch region {
        case .europe: rfRegionsEurope
        case .usa: rfRegionsUsa
        case .australiaNewZealand: rfRegionsAustraliaNewZealand
        case .hongKong: rfRegionsHongKong
        case .india: rfRegionsIndia
        case .israel: rfRegionsIsrael
        case .russia: rfRegionsRussia
        case .china: rfRegionsChina
        case .usaLongRange: rfRegionsUsaLongRange
        case .europeLongRange: rfRegionsEuropeLongRange
        case .japan: rfRegionsJapan
        case .korea: rfRegionsKorea
        case .defaultEU: rfRegionsDefaultEu
        case .unknown, nil: rfRegionsUnknown
        }
    }

    /// `ui.panel.config.zwave_js.security_classes.<class>.title`
    func securityClass(_ securityClass: ZWaveJSSecurityClass) -> String {
        switch securityClass {
        case .none: securityClassesNoneTitle
        case .s2Unauthenticated: securityClassesS2UnauthenticatedTitle
        case .s2Authenticated: securityClassesS2AuthenticatedTitle
        case .s2AccessControl: securityClassesS2AccessControlTitle
        case .s0Legacy: securityClassesS0LegacyTitle
        case .temporary, .unknown: securityClass.name
        }
    }

    /// `ui.panel.config.zwave_js.dashboard.statistics.<figure>.label` and `.tooltip`.
    func statistic(_ figure: ZWaveJSControllerStatistics.Figure) -> (label: String, tooltip: String) {
        switch figure {
        case .messagesTX: (dashboardStatisticsMessagesTxLabel, dashboardStatisticsMessagesTxTooltip)
        case .messagesRX: (dashboardStatisticsMessagesRxLabel, dashboardStatisticsMessagesRxTooltip)
        case .messagesDroppedTX: (
                dashboardStatisticsMessagesDroppedTxLabel,
                dashboardStatisticsMessagesDroppedTxTooltip
            )
        case .messagesDroppedRX: (
                dashboardStatisticsMessagesDroppedRxLabel,
                dashboardStatisticsMessagesDroppedRxTooltip
            )
        case .nak: (dashboardStatisticsNakLabel, dashboardStatisticsNakTooltip)
        case .can: (dashboardStatisticsCanLabel, dashboardStatisticsCanTooltip)
        case .timeoutACK: (dashboardStatisticsTimeoutAckLabel, dashboardStatisticsTimeoutAckTooltip)
        case .timeoutResponse: (dashboardStatisticsTimeoutResponseLabel, dashboardStatisticsTimeoutResponseTooltip)
        case .timeoutCallback: (dashboardStatisticsTimeoutCallbackLabel, dashboardStatisticsTimeoutCallbackTooltip)
        }
    }

    /// The title of a step of the dialog that adds a device
    /// (`ui.panel.config.zwave_js.add_node.<key>`, ``ZWaveJSAddNodeStage/titleKey``).
    func addNodeTitle(for stage: ZWaveJSAddNodeStage) -> String {
        switch stage.titleKey {
        case "qr.scan_code": addNodeQrScanCode
        case "qr.manual.title": addNodeQrManualTitle
        case "qr.other_add_options": addNodeQrOtherAddOptions
        case "searching_devices": addNodeSearchingDevices
        case "specific_device.title": addNodeSpecificDeviceTitle
        case "security_options": addNodeSecurityOptions
        case "validate_dsk_pin.title": addNodeValidateDskPinTitle
        case "configure_device.title": addNodeConfigureDeviceTitle
        case "added_insecure.title": addNodeAddedInsecureTitle
        case "grant_security_classes.title": addNodeGrantSecurityClassesTitle
        case "add_device_failed": addNodeAddDeviceFailed
        default: addNodeTitle
        }
    }

    /// `ui.panel.config.zwave_js.add_node.added_insecure.low_security_reason.<reason>`
    func lowSecurityReason(_ reason: Int) -> String? {
        switch reason {
        case 0: addNodeAddedInsecureLowSecurityReason0
        case 1: addNodeAddedInsecureLowSecurityReason1
        case 2: addNodeAddedInsecureLowSecurityReason2
        case 3: addNodeAddedInsecureLowSecurityReason3
        case 4: addNodeAddedInsecureLowSecurityReason4
        case 5: addNodeAddedInsecureLowSecurityReason5
        case 6: addNodeAddedInsecureLowSecurityReason6
        case 7: addNodeAddedInsecureLowSecurityReason7
        case 8: addNodeAddedInsecureLowSecurityReason8
        case 9: addNodeAddedInsecureLowSecurityReason9
        default: nil
        }
    }

    /// The name of the security strategy a search runs with, as the searching step writes it:
    /// S0, insecure, or the default.
    func strategyName(_ strategy: ZWaveJSInclusionStrategy) -> String {
        switch strategy {
        case .securityS0: addNodeSelectStrategyS0Label
        case .insecure: addNodeSelectStrategyInsecureLabel
        default: addNodeSelectStrategyDefaultLabel
        }
    }
}
