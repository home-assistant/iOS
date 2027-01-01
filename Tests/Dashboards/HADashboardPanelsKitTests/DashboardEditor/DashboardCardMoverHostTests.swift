@testable import HADashboardPanelsKit
@testable import HADashboardUIKit
import Testing

@MainActor
struct DashboardCardMoverHostTests {
    private func mover(
        drawn: HADashboardValue
    ) -> DashboardCardMover {
        DashboardCardMover(
            host: DashboardPanelsPreviewHost(context: DashboardContext()),
            server: "home",
            urlPath: nil,
            viewIndex: 0,
            drawn: drawn,
            queue: DashboardCardMoveQueue()
        ) {}
    }

    private let cards: HADashboardValue = ["views": [["cards": [["type": "tile", "entity": "light.a"]]]]]
    private let place: DashboardConfigPath = ["views", 0, "cards", 0]

    @Test func onlyWhatTheConfigurationHasCanMove() {
        let card = HADashboardParser.view(from: ["cards": [["type": "tile", "entity": "light.a"]]]).cards[0]
        #expect(mover(drawn: cards).place(of: card, in: ["cards"]) == place)
        let generated: HADashboardValue = ["strategy": ["type": "original-states"]]
        #expect(mover(drawn: generated).place(of: card, in: ["cards"]) == nil)
    }
}
