import HADashboardUIKit
import SwiftUI

/// Moving the data to another disk (`dialog-move-datadisk`), in a sheet's stack: what the move
/// does and how long it is said to take, the disk to move to, and the button that starts it. The
/// host reboots and Home Assistant is away for as long as the move takes: the button says what
/// it does, and nothing is moved until it is pressed.
struct DashboardMoveDataDiskView<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @ObservedObject private var host: Host
    @State private var state = DashboardSystemLoadState<[DataDisk]>.loading
    @State private var currentPath = ""
    @State private var minutes = 0
    @State private var selected: String?
    @State private var isMoving = false
    @State private var failure: String?

    init(host: Host) {
        self.host = host
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    var body: some View {
        Group {
            switch state {
            case let .loaded(disks) where disks.isEmpty:
                ScrollView {
                    HAAlertView(title: strings.dataDiskNoDevicesTitle, alertType: .info) {
                        Text(strings.dataDiskNoDevicesText)
                    }
                    .padding(DesignSystem.Spaces.two)
                }
            case let .loaded(disks):
                if isMoving {
                    VStack(spacing: DesignSystem.Spaces.two) {
                        ProgressView()
                        Text(strings.dataDiskMovingDescription)
                            .multilineTextAlignment(.center)
                    }
                    .padding(DesignSystem.Spaces.two)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    list(disks)
                }
            case .loading:
                DashboardSystemLoadingView(failure: nil)
            case let .failed(message):
                DashboardSystemLoadingView(failure: .some(message ?? strings.hardwareFailedToGet))
            }
        }
        .navigationTitle(isMoving ? strings.dataDiskMoving : strings.dataDiskTitle)
        .navigationBarTitleDisplayMode(.inline)
        .interactiveDismissDisabled(isMoving)
        .toolbar {
            if !isMoving {
                ToolbarItem(placement: .cancellationAction) {
                    Button(panelStrings.cancelLabel) {
                        dismiss()
                    }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.dataDiskMove, role: .destructive) {
                        Task {
                            await move()
                        }
                    }
                    .disabled(selected == nil)
                }
            }
        }
        .alert(strings.dataDiskFailed, isPresented: Binding(get: { failure != nil }, set: { isPresented in
            if !isPresented {
                failure = nil
                dismiss()
            }
        }), presenting: failure) { _ in
            Button(panelStrings.okLabel, role: .cancel) {}
        } message: { message in
            Text(message)
        }
        .task {
            await load()
        }
    }

    private func list(_ disks: [DataDisk]) -> some View {
        HAInsetList {
            Section {
                ForEach(disks) { disk in
                    Button {
                        selected = disk.id
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("\(disk.vendor) \(disk.model)".trimmingCharacters(in: .whitespaces))
                                    .haTextStyle(.primary)
                                Text(strings.dataDiskExtra(
                                    Measurement(value: disk.size, unit: UnitInformationStorage.bytes)
                                        .formatted(.byteCount(style: .file).locale(locale)),
                                    disk.serial
                                ))
                                .haFont(.footnote)
                                .haTextStyle(.secondary)
                            }
                            Spacer(minLength: 8)
                            if selected == disk.id {
                                Image(systemSymbol: .checkmark)
                            }
                        }
                    }
                }
            } header: {
                Text(strings.dataDiskSelect)
            } footer: {
                Text(strings.dataDiskDescription(currentPath, minutes))
            }
        }
    }

    /// `_loadDisks`, with the host's disk use and startup time for the estimate.
    private func load() async {
        if case let .success(value) = await host.systemPages(.operatingSystemInfo) {
            currentPath = value["data_disk"]?.stringValue ?? ""
        }
        if case let .success(value) = await host.systemPages(.hostInfo) {
            minutes = DataDisk.moveMinutes(
                diskUsedGB: value["disk_used"]?.doubleValue ?? 0,
                startupSeconds: value["startup_time"]?.doubleValue
            )
        }
        switch await host.systemPages(.dataDisks) {
        case let .success(value):
            state = .loaded(DataDisk.list(value: value))
        case let .failure(error):
            state = .failed(error.message)
        }
    }

    /// `_moveDatadisk`: the host goes away while it moves, so an answer that never comes is not
    /// a failure; one the Supervisor gives is said.
    private func move() async {
        guard let selected else {
            return
        }
        isMoving = true
        if case let .failure(error) = await host.systemPages(.moveDataDisk(device: selected)),
           let message = error.message, host.coreState == .running {
            failure = message
            isMoving = false
        }
    }
}

#Preview {
    NavigationStack {
        DashboardMoveDataDiskView(host: SystemPagesMachineFixtures.host())
    }
}
