import HADashboardUIKit
import SwiftUI

/// The host's name on the network (`supervisor-hostname`), on a server that runs a Supervisor: a
/// field and its Save, which sends it to the Supervisor as the frontend does, without asking.
struct DashboardNetworkHostnameSection<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    @State private var hostname: String
    @State private var isProcessing = false
    @State private var notice: DashboardMachineNotice?

    init(host: Host, hostname: String) {
        self.host = host
        _hostname = State(initialValue: hostname)
    }

    private var strings: SystemPagesMachineStrings {
        pagesStrings.machine
    }

    var body: some View {
        Section {
            HAInput(
                label: strings.hostnameTitle,
                text: $hostname,
                placeholder: "homeassistant",
                keepsCase: true,
                isDisabled: isProcessing
            )
            Button {
                Task {
                    await save()
                }
            } label: {
                HStack {
                    Text(strings.save)
                    if isProcessing {
                        Spacer()
                        ProgressView()
                    }
                }
            }
            .disabled(isProcessing)
            .machineNotice($notice)
        } header: {
            Text(strings.hostnameTitle)
        } footer: {
            Text(strings.hostnameDescription)
        }
    }

    /// `POST /host/options` with the name, as it is typed.
    private func save() async {
        isProcessing = true
        defer { isProcessing = false }
        if case let .failure(failure) = await host.systemPages(.setHostname(hostname)) {
            notice = DashboardMachineNotice(title: strings.hostnameFailed, message: failure.message)
        }
    }
}

#Preview {
    List {
        DashboardNetworkHostnameSection(host: SystemPagesMachineFixtures.host(), hostname: "homeassistant")
    }
}
