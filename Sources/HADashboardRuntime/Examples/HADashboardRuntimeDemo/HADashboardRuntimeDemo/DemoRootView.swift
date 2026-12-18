import HADashboardRuntime
import SwiftUI

/// Picks one of the demo's servers and shows what the runtime makes of it: the views of the
/// home dashboard it generates, the summary panels, and what the entity rules say of each entity.
struct DemoRootView: View {
    @StateObject private var model = DemoModel()

    var body: some View {
        NavigationStack {
            List {
                Section {
                    Picker("Server", selection: $model.server) {
                        ForEach(DemoServer.allCases) { server in
                            Text(server.title).tag(server)
                        }
                    }
                } footer: {
                    Text("Each server is a set of answers kept in the app: no server is needed.")
                }
                Section("Home dashboard") {
                    if model.viewPaths.isEmpty {
                        Text("No views").foregroundStyle(.secondary)
                    }
                    ForEach(model.viewPaths, id: \.self) { path in
                        viewLink(path)
                    }
                }
                if !model.summaryPanels.isEmpty {
                    Section("Summary panels") {
                        ForEach(model.summaryPanels, id: \.self) { path in
                            viewLink(path)
                        }
                    }
                }
                Section("Entities") {
                    ForEach(model.entities) { summary in
                        DemoEntityRow(summary: summary)
                    }
                }
            }
            .navigationTitle("HADashboardRuntime")
        }
    }

    private func viewLink(_ path: String) -> some View {
        NavigationLink(path) {
            if let view = model.view(atPath: path) {
                DemoJSONView(title: view.title ?? path, value: view.raw)
            }
        }
    }
}

#Preview {
    DemoRootView()
}
