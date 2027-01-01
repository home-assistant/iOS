import HADashboardUIKit
import SwiftUI

/// The storage page of Home Assistant's settings (`ha-config-section-storage`): the disk's use,
/// the database and the disk's lifetime as ``DashboardStoragePage`` draws them, and on a server
/// with a Supervisor the bar's menu to the storage mounted beside the data disk and to moving the
/// data to another disk.
public struct DashboardSystemStoragePage<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var hasSupervisor = false
    @State private var isShowingMounts = false
    @State private var isMovingDataDisk = false

    public init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    public var body: some View {
        DashboardStoragePage(host: host)
            .toolbar {
                if hasSupervisor {
                    ToolbarItem(placement: .topBarTrailing) {
                        Menu {
                            Button {
                                isShowingMounts = true
                            } label: {
                                Label(strings.mountsTitle, systemSymbol: .externaldriveConnectedToLineBelow)
                            }
                            Button {
                                isMovingDataDisk = true
                            } label: {
                                Label(strings.dataDiskTitle, systemSymbol: .arrowRightArrowLeft)
                            }
                        } label: {
                            Label(strings.menu, systemSymbol: .ellipsisCircle)
                        }
                    }
                }
            }
            .navigationDestination(isPresented: $isShowingMounts) {
                DashboardStorageMountsPage(host: host)
                    .modifier(host.surroundings())
            }
            .sheet(isPresented: $isMovingDataDisk) {
                NavigationStack {
                    DashboardMoveDataDiskView(host: host)
                }
                .modifier(host.surroundings())
            }
            .task {
                hasSupervisor = await SystemPagesComponents.hasSupervisor(host)
            }
    }
}

#Preview {
    NavigationStack {
        DashboardSystemStoragePage(host: SystemPagesMachineFixtures.host())
    }
}
