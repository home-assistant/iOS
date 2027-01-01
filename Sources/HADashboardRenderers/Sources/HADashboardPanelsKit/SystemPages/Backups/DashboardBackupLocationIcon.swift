import HADashboardUIKit
import SwiftUI

/// A location's icon (`_renderAgentIcon`): a disk, a network storage, or its integration's own.
struct DashboardBackupLocationIcon: View {
    let agentId: String

    var body: some View {
        if BackupAgent.isLocal(agentId) || BackupAgent.isNetworkMount(agentId) {
            MaterialDesignIconsImage(icon: DashboardBackupSupport.icon(of: agentId), size: 24)
        } else {
            DashboardIntegrationIcon(domain: BackupAgent.domain(of: agentId), size: 24)
        }
    }
}

#Preview {
    HStack {
        DashboardBackupLocationIcon(agentId: BackupAgent.coreLocal)
        DashboardBackupLocationIcon(agentId: "hassio.nas")
        DashboardBackupLocationIcon(agentId: BackupAgent.cloud)
    }
}
