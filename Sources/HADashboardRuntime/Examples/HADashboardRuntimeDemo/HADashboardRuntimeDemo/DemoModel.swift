import Foundation
import HADashboardRuntime

/// The runtime over one of the demo's servers: the context its states are read through, and the
/// dashboards generated from its answers.
@MainActor
final class DemoModel: ObservableObject {
    @Published var server: DemoServer {
        didSet {
            load()
        }
    }

    @Published private(set) var context = DashboardContext()
    @Published private(set) var data = DashboardServerData()
    private(set) var generator = DashboardGenerator()

    init(server: DemoServer = .familyHouse) {
        self.server = server
        load()
    }

    /// The paths of the home dashboard's views, in its order.
    var viewPaths: [String] {
        generator.home?.views.compactMap(\.path) ?? []
    }

    /// The summary panels this server has.
    var summaryPanels: [String] {
        HADashboardStrategyResolver.summaryPanels.sorted().filter { generator.isSummaryPanel($0, context: context) }
    }

    func view(atPath path: String) -> HADashboardView? {
        generator.view(atPath: path, context: context, data: data)
    }

    /// Every entity, by name.
    var entities: [EntitySummary] {
        context.states.all
            .map { entity in
                EntitySummary(entity: entity, presenter: context.presenter)
            }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    private func load() {
        let context = DashboardContext(states: DashboardStateStore(entities: server.states))
        let data = server.data
        let generator = DashboardGenerator()
        generator.regenerate(context: context, data: data, fallbackLanguage: "en")
        self.context = context
        self.data = data
        self.generator = generator
    }
}
