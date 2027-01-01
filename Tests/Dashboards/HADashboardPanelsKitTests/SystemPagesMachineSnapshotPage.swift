import Foundation
@testable import HADashboardPanelsKit
import HADashboardUIKit
import SwiftUI

/// Each of the machine's pages of the system pages' folder the snapshot tests draw, on the fixture
/// host, once it has read what it shows.
enum SystemPagesMachineSnapshotPage: String, CaseIterable {
    /// The network page on Home Assistant OS: hostname, interfaces, addresses, adapters, HTTP.
    case network
    /// The network page on a server without a Supervisor.
    case networkCore = "network-core"
    /// The hardware page on Home Assistant OS, with a minute of readings.
    case hardware
    /// The hardware page on a server without a Supervisor, before its first reading.
    case hardwareCore = "hardware-core"
    /// Every device the Supervisor sees.
    case hardwareAll = "hardware-all"
    /// `/config/hardware/all` on a server without a Supervisor: the overview, as the frontend
    /// redirects the address.
    case hardwareAllCore = "hardware-all-core"
    /// The storage page on Home Assistant OS, with its menu in the bar.
    case storage
    /// The storage mounted beside the data disk, one of which failed.
    case storageMounts = "storage-mounts"
    /// Moving the data disk: the disk to move to.
    case moveDataDisk = "move-data-disk"

    /// The whole of a long page, at a phone's width.
    var size: CGSize {
        switch self {
        case .network, .networkCore: CGSize(width: 402, height: 2600)
        case .hardware, .storage: CGSize(width: 402, height: 1000)
        default: PanelSnapshotRenderer.phone
        }
    }

    /// The server the page is drawn on, for one drawing.
    @MainActor
    func host() -> DashboardSystemPagesPreviewHost {
        let isCore = self == .networkCore || self == .hardwareCore || self == .hardwareAllCore
        let host = SystemPagesMachineFixtures.host(supervisor: !isCore)
        if self == .hardwareCore || self == .hardwareAllCore {
            host.subscriptionMessages["hardware/subscribe_system_status"] = []
        }
        return host
    }

    /// The page on a host, in a stack, as the app pushes it.
    @MainActor
    func view(host: DashboardSystemPagesPreviewHost) -> some View {
        NavigationStack {
            switch self {
            case .network, .networkCore: SystemPagesRouteView(route: .network, host: host)
            case .hardware, .hardwareCore: SystemPagesRouteView(route: .hardware, host: host)
            case .hardwareAll, .hardwareAllCore: SystemPagesRouteView(route: .hardwareAll, host: host)
            case .storage: SystemPagesRouteView(route: .storage, host: host)
            case .storageMounts: DashboardStorageMountsPage(host: host)
            case .moveDataDisk: DashboardMoveDataDiskView(host: host)
            }
        }
        .environmentObject(host.context)
        .environment(\.dashboardPanelNow, DashboardSystemPreviewServer.now)
    }
}
