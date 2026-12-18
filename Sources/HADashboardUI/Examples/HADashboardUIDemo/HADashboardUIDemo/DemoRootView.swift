import HADashboardUI
import SFSafeSymbols
import SwiftUI

/// The views of the preview home's dashboard, each drawn by the renderer when picked, and its
/// entities, each opening its details. Whatever a card asks for opens over all of it.
struct DemoRootView: View {
    @StateObject private var host = DemoHost()

    var body: some View {
        NavigationStack(path: $host.path) {
            List {
                Section("Dashboard views") {
                    ForEach(host.views, id: \.path) { view in
                        NavigationLink(value: view.path ?? "") {
                            Label(view.title ?? view.path?.capitalized ?? "", systemSymbol: .squareGrid2x2)
                        }
                    }
                }
                Section("Entity details") {
                    ForEach(DashboardPreviewFixtures.entities, id: \.entityId) { entity in
                        Button {
                            host.moreInfo = DashboardMoreInfoTarget(entityId: entity.entityId)
                        } label: {
                            LabeledContent(host.context.entityName(entity.entityId), value: entity.entityId)
                        }
                        .tint(.primary)
                    }
                }
            }
            .navigationTitle("HADashboardUI")
            .navigationDestination(for: String.self) { path in
                if let view = host.view(atPath: path) {
                    DemoDashboardScreen(view: view)
                }
            }
        }
        .environmentObject(host.context)
        .sheet(item: $host.moreInfo) { target in
            DashboardMoreInfoView(entity: host.context.states.observable(for: target.entityId)) {
                host.moreInfo = nil
            }
            .environmentObject(host.context)
            .presentationDetents(DashboardMoreInfoView.detents(forEntityId: target.entityId))
        }
        .alert(
            host.message ?? "",
            isPresented: Binding(get: { host.message != nil }, set: {
                if !$0 {
                    host.message = nil
                }
            })
        ) {
            Button("OK", role: .cancel) {}
        }
    }
}

#Preview {
    DemoRootView()
}
