import SFSafeSymbols
import Shared
import SwiftUI

/// Lists the dashboards of every server, to add one as a CarPlay tab.
struct CarPlayDashboardPickerView: View {
    @Environment(\.dismiss) private var dismiss

    /// The dashboards that already are a tab.
    let excluded: [CarPlayDashboardTab]
    let onSelect: (CarPlayDashboardTab) -> Void

    @State private var groups: [(server: Server, dashboards: [CarPlayDashboardTab])] = []

    var body: some View {
        NavigationStack {
            List {
                if groups.isEmpty {
                    Text(L10n.CarPlay.Config.Tabs.Dashboard.Empty.title)
                        .foregroundStyle(.secondary)
                }
                ForEach(groups, id: \.server.identifier) { group in
                    Section {
                        ForEach(group.dashboards, id: \.self) { dashboard in
                            Button {
                                onSelect(dashboard)
                                dismiss()
                            } label: {
                                Label {
                                    Text(dashboard.name)
                                        .foregroundStyle(Color.primary)
                                } icon: {
                                    Image(uiImage: dashboard.icon.image(
                                        ofSize: CGSize(width: 24, height: 24),
                                        color: .haPrimary
                                    ))
                                }
                            }
                        }
                    } header: {
                        if Current.servers.all.count > 1 {
                            Text(group.server.info.name)
                        }
                    }
                }
            }
            .navigationTitle(L10n.CarPlay.Config.Tabs.Dashboard.Add.title)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    CloseButton(size: .medium) {
                        dismiss()
                    }
                }
            }
        }
        .onAppear(perform: load)
    }

    private func load() {
        groups = Current.servers.all.compactMap { server in
            let dashboards = CarPlayDashboardTab.available(for: server).filter { !excluded.contains($0) }
            return dashboards.isEmpty ? nil : (server, dashboards)
        }
    }
}

#Preview {
    CarPlayDashboardPickerView(excluded: []) { _ in }
}
