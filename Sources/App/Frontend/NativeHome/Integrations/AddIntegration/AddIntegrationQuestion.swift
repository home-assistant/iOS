import Foundation
import HADashboardPanelsKit
import Shared

/// What the frontend says or asks before it adds an integration, in its words.
enum AddIntegrationQuestion: Equatable {
    /// A link leads to the set-up of an integration.
    case new(IntegrationDescription)
    /// Another integration sets it up (`supported_brand_flow`).
    case supportedBy(IntegrationDescription, supporter: IntegrationDescription)
    /// It allows one entry and has it (`dialog-single-config-entry-warning`).
    case alreadySetUp(IntegrationDescription)
    /// It is set up in YAML (`dialog-yaml-integration`).
    case yaml(IntegrationDescription)
    /// A link leads to an integration that has no set-up here (`no_config_flow`).
    case noSetUp
    /// A protocol a device is to be added through is not set up (`protocolIntegrationPicked`).
    case protocolMissing(IntegrationProtocol, brand: String?)

    var title: String {
        switch self {
        case let .new(integration):
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigIntegrationsConfirmNew,
                ["integration": integration.name]
            )
        case let .supportedBy(integration, _):
            integration.name
        case .alreadySetUp:
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowSingleConfigEntryTitle
        case .yaml:
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowYamlOnlyTitle
        case .noSetUp:
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowError
        case let .protocolMissing(integration, _):
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigIntegrationsConfigFlowMissingZwaveZigbeeTitle,
                ["integration": integration.name]
            )
        }
    }

    var text: String? {
        switch self {
        case .new:
            nil
        case let .supportedBy(integration, supporter):
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigIntegrationsConfigFlowSupportedBrandFlow,
                ["supported_brand": integration.name, "flow_domain_name": supporter.name]
            )
        case let .alreadySetUp(integration):
            FrontendStrings.format(
                FrontendStrings.uiPanelConfigIntegrationsConfigFlowSingleConfigEntry,
                ["integration_name": integration.name]
            )
        case .yaml:
            FrontendStrings.format(FrontendStrings.uiPanelConfigIntegrationsConfigFlowYamlOnly, [:])
        case .noSetUp:
            FrontendStrings.uiPanelConfigIntegrationsConfigFlowNoConfigFlow
        case let .protocolMissing(integration, brand):
            FrontendStrings.format(
                integration == .matter
                    ? FrontendStrings.uiPanelConfigIntegrationsConfigFlowMissingMatter
                    : FrontendStrings.uiPanelConfigIntegrationsConfigFlowMissingZwaveZigbee,
                [
                    "integration": integration.name,
                    "brand": brand ?? integration.name,
                    "supported_hardware_link": FrontendStrings.uiPanelConfigIntegrationsConfigFlowSupportedHardware,
                ]
            )
        }
    }

    /// The word on the button that goes on; `nil` where there is nothing to go on with.
    var confirm: String? {
        switch self {
        case .new, .supportedBy: FrontendStrings.uiCommonOk
        case .alreadySetUp: FrontendStrings.uiPanelConfigIntegrationsConfigFlowShowIntegration
        // Home Assistant documents its own.
        case let .yaml(integration):
            integration.isCustom ? nil : FrontendStrings.uiPanelConfigIntegrationsConfigFlowOpenDocumentation
        case .noSetUp: nil
        case .protocolMissing: FrontendStrings.uiPanelConfigIntegrationsConfigFlowProceed
        }
    }
}
