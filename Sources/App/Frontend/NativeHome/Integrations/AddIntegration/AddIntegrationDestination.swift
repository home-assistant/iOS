import Foundation
import HADashboardPanelsKit

/// What "Add integration" opens for what was picked.
enum AddIntegrationDestination: Equatable {
    /// Every discovered device.
    case discovered
    /// The discovered devices of one integration.
    case discoveredGroup(domain: String)
    /// A brand's integrations, a protocol's "Add device", or an integration's discovered devices.
    case page(IntegrationDescription)
    case flow(DataEntryFlowStart)
    /// The page that searches for Zigbee devices.
    case zigbee
    case zwaveJS(entryId: String)
    case matter
    /// A page of the settings.
    case address(String)
    case documentation(URL)
    /// What is asked after another question.
    case question(AddIntegrationQuestion)
}
