import HADashboardUI
import Shared
import SwiftUI

/// The devices the integrations discovered, as the integrations page lists them under
/// "Discovered" (`ha-config-flow-card`), drawn the way the app's settings are: each with its
/// integration's icon, an Add button, and Ignore where the device can be ignored. It follows the
/// flows as they come and go.
struct NativeDiscoveredDevicesPage: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @State private var page: DiscoveredDevicesPage?
    @State private var error: String?

    init(viewModel: NativeHomeViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        Group {
            if let page {
                list(page)
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(L10n.NativeHome.Discovered.title)
        .navigationBarTitleDisplayMode(.large)
        // Again whenever a device is discovered or set up.
        .task(id: viewModel.discoveredFlows.keys.sorted()) {
            page = await viewModel.discoveredDevices()
        }
        .alert(
            L10n.errorLabel,
            isPresented: Binding(get: { error != nil }, set: { if !$0 { error = nil } }),
            presenting: error
        ) { _ in
            Button(L10n.okLabel, role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    private func list(_ page: DiscoveredDevicesPage) -> some View {
        List {
            Section {
                if page.rows.isEmpty {
                    Text(L10n.NativeHome.Discovered.none)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
                ForEach(page.rows) { row in
                    rowView(row)
                }
            }
        }
        .listStyle(.insetGrouped)
    }

    private func rowView(_ row: DiscoveredDeviceRow) -> some View {
        HStack(spacing: DesignSystem.Spaces.oneAndHalf) {
            NativeIntegrationIcon(domain: row.flow.handler)
            VStack(alignment: .leading, spacing: 2) {
                Text(row.title)
                Text(row.integration)
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
            .lineLimit(2)
            Spacer(minLength: .zero)
            Button(L10n.NativeHome.Discovered.add) {
                // The flow that sets the device up has no native version yet.
                viewModel.router.present(unavailable: L10n.NativeHome.Discovered.addDevice)
            }
            .buttonStyle(.bordered)
            .buttonBorderShape(.capsule)
        }
        .swipeActions(edge: .trailing) {
            if row.flow.canBeIgnored {
                Button(L10n.NativeHome.Discovered.ignore) {
                    ignore(row)
                }
                .tint(Color(uiColor: .systemGray))
            }
        }
        .contextMenu {
            if let url = row.flow.configurationURL {
                Link(destination: url) {
                    Label(L10n.NativeHome.Discovered.openConfigurationUrl, systemSymbol: .gearshape)
                }
            }
            if row.flow.canBeIgnored {
                Button {
                    ignore(row)
                } label: {
                    Label(L10n.NativeHome.Discovered.ignore, systemSymbol: .eyeSlash)
                }
            }
        }
    }

    private func ignore(_ row: DiscoveredDeviceRow) {
        Task {
            error = await viewModel.ignore(row)
        }
    }
}

#Preview {
    NavigationStack {
        NativeDiscoveredDevicesPage(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
    }
}
