import Foundation
import HADashboardPanelsKit
import HADashboardUIKit
@testable import HomeAssistant
import SwiftUI

/// The Matter panel's pages and device dialogs in the states the snapshot tests draw them, on
/// the fixture host, each in the stack it is pushed on or the sheet it is shown in.
enum MatterSnapshotPage: String, CaseIterable {
    case dashboard
    case options
    case addDevice = "add-device"
    case addDeviceController = "add-device-controller"
    case visualization
    case pingNode = "ping-node"
    case reinterviewNode = "reinterview-node"
    case manageFabrics = "manage-fabrics"
    case openCommissioningWindow = "open-commissioning-window"

    @MainActor
    @ViewBuilder
    func view() -> some View {
        let host = DashboardIntegrationsPreviewFixtures.host()
        NavigationStack {
            switch self {
            case .dashboard: MatterDashboardPage(host: host)
            case .options: MatterOptionsPage(host: host)
            case .addDevice: MatterAddDeviceSheet(host: host)
            case .addDeviceController: MatterAddDeviceSheet(host: host, model: Self.askingForTheController(host))
            case .visualization: MatterVisualizationPage(host: host)
            case .pingNode: MatterPingNodeSheet(host: host, deviceId: "matter-1")
            case .reinterviewNode: MatterReinterviewNodeSheet(host: host, deviceId: "matter-1")
            case .manageFabrics: MatterManageFabricsSheet(host: host, deviceId: "matter-1")
            case .openCommissioningWindow: MatterOpenCommissioningWindowSheet(host: host, deviceId: "matter-1")
            }
        }
        .integrationsDestination(host: host)
        .environmentObject(host.context)
        .environment(\.haProgressBarFixedPhase, 0.375)
    }

    /// A step after the first, with the way back.
    @MainActor
    private static func askingForTheController(_ host: DashboardPanelsPreviewHost) -> MatterAddDeviceModel {
        let model = MatterAddDeviceModel(host: host)
        model.go(to: .existing)
        return model
    }
}
