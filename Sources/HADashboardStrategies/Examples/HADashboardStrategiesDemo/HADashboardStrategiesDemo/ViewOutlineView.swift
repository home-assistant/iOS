import HADashboardKit
import HADashboardStrategies
import SwiftUI

/// One generated view as an outline: its badges, each section with its cards, the cards of a panel
/// view, and the sidebar. A summary card says what `HomeSummaryCalculator` works out for it.
struct ViewOutlineView: View {
    let view: HADashboardView
    let hass: HomeAssistantSnapshot
    @State private var showsJSON = false

    var body: some View {
        let calculator = HomeSummaryCalculator(hass: hass)
        List {
            Section {
                LabeledContent("Type", value: "\(view.type)")
                if view.type == .sections {
                    LabeledContent("Columns", value: "\(view.maxColumns)")
                }
                if let header = view.header?.card {
                    LabeledContent("Header", value: header.raw["content"]?.stringValue ?? header.type)
                }
                ForEach(view.badges, id: \.id) { badge in
                    LabeledContent("Badge", value: badge.raw["entity"]?.stringValue ?? badge.type)
                }
            }
            ForEach(Array(view.sections.enumerated()), id: \.element.id) { index, section in
                Section {
                    ForEach(section.cards) { card in
                        CardOutlineRow(card: card, status: status(of: card, calculator: calculator))
                    }
                } header: {
                    Text("Section \(index + 1), \(section.columnSpan) wide"
                        + (section.visibility.isEmpty ? "" : ", conditional"))
                }
            }
            if !view.cards.isEmpty {
                Section {
                    ForEach(view.cards) { card in
                        CardOutlineRow(card: card, status: status(of: card, calculator: calculator))
                    }
                } header: {
                    Text("Cards")
                }
            }
            ForEach(view.sidebar?.sections ?? []) { section in
                Section {
                    ForEach(section.cards) { card in
                        CardOutlineRow(card: card, status: status(of: card, calculator: calculator))
                    }
                } header: {
                    Text("Sidebar")
                }
            }
        }
        .navigationTitle(view.title ?? view.path ?? "View")
        .toolbar {
            Button("JSON") {
                showsJSON = true
            }
        }
        .sheet(isPresented: $showsJSON) {
            NavigationStack {
                JSONTextView(value: view.raw)
                    .navigationTitle("Generated configuration")
                    .navigationBarTitleDisplayMode(.inline)
                    .toolbar {
                        Button("Done") {
                            showsJSON = false
                        }
                    }
            }
        }
    }

    /// What a summary card says for the home's current states. `nil` for other cards.
    private func status(of card: HADashboardCard, calculator: HomeSummaryCalculator) -> String? {
        guard case let .homeSummary(summary) = card.content else {
            return nil
        }
        return SummaryStatusText.text(for: calculator.status(of: summary) { hass.states[$0]?.state })
    }
}

#Preview {
    let hass = FixtureHomeID.familyHouse.snapshot(isAdmin: true)
    let resolver = HADashboardStrategyResolver(hass: hass)
    return NavigationStack {
        if let overview = resolver.homeDashboard().views.first {
            ViewOutlineView(view: resolver.view(overview), hass: hass)
        }
    }
}
