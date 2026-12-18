import SwiftUI

/// The demo's first screen: pick a fixture home, and whether the user is an administrator.
struct HomePickerView: View {
    @State private var isAdmin = true

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(FixtureHomeID.allCases) { home in
                        NavigationLink {
                            DashboardOutlineView(hass: home.snapshot(isAdmin: isAdmin), title: home.title)
                        } label: {
                            VStack(alignment: .leading, spacing: 4) {
                                Text(home.title)
                                Text(home.summary)
                                    .font(.footnote)
                                    .foregroundStyle(.secondary)
                            }
                        }
                    }
                } header: {
                    Text("Fixture homes")
                }
                Section {
                    Toggle("Administrator", isOn: $isAdmin)
                } footer: {
                    Text("Administrators get the cards and buttons that lead into the settings. No server is needed.")
                }
            }
            .navigationTitle("Strategies")
        }
    }
}

#Preview {
    HomePickerView()
}
