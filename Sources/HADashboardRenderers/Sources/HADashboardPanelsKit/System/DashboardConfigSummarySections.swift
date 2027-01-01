import HADashboardUIKit
import SwiftUI

/// What the first screen of Home Assistant's settings shows above its pages
/// (`ha-config-dashboard`): the repairs waiting and the updates to install, the first two of each
/// (or all three when there are three) with a row to the rest. A host puts these sections at the
/// top of its settings list.
///
/// An issue pushes its details; an update opens its entity's details, where it is installed.
public struct DashboardConfigSummarySections<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @ObservedObject private var host: Host
    @ObservedObject private var states: DashboardStateStore
    @State private var repairs: RepairsPage?
    @State private var repairing: DataEntryFlowStart?

    public init(host: Host) {
        self.host = host
        self.states = host.context.states
    }

    private var strings: DashboardSystemStrings {
        panelStrings.system
    }

    /// The first two of a list, or all three when there are three: what the frontend shows.
    private static func shown<Item>(_ items: [Item]) -> ArraySlice<Item> {
        items.prefix(items.count == 3 ? 3 : 2)
    }

    public var body: some View {
        let issues = repairs?.issues(showingIgnored: false) ?? []
        let updates = UpdatesPage(entities: states.all, presenter: host.context.presenter, showsSkipped: false)
            .groups.flatMap(\.rows)
        Group {
            if let repairs, !issues.isEmpty {
                Section(strings.summaryRepairs(issues.count)) {
                    ForEach(Self.shown(issues)) { issue in
                        NavigationLink {
                            issueView(issue, page: repairs)
                        } label: {
                            DashboardRepairsIssueRow(issue: issue, title: repairs.title(of: issue))
                        }
                    }
                    if issues.count > 3 {
                        NavigationLink(strings.summaryShowAllRepairs) {
                            DashboardRepairsPage(host: host)
                                .modifier(host.surroundings())
                        }
                    }
                }
            }
            if !updates.isEmpty {
                Section(strings.summaryUpdates(updates.count)) {
                    ForEach(Self.shown(updates)) { row in
                        Button {
                            host.context.run(.moreInfo(entityId: row.entityId))
                        } label: {
                            DashboardUpdateRow(row: row)
                        }
                        .haTextTint()
                    }
                    if updates.count > 3 {
                        NavigationLink(strings.summaryShowAllUpdates) {
                            DashboardUpdatesPage(host: host)
                                .modifier(host.surroundings())
                        }
                    }
                }
            }
        }
        .environmentObject(host.context)
        .task {
            repairs = await host.repairs()
        }
    }

    private func issueView(_ issue: RepairsIssue, page: RepairsPage) -> some View {
        DashboardRepairsIssueView(
            issue: issue,
            page: page,
            onSetIgnored: { isIgnored in
                let error = await host.setIgnored(isIgnored, issue: issue)
                repairs = await host.repairs()
                return error
            },
            onRepair: {
                repairing = .repair(issue)
            }
        )
        .modifier(host.surroundings())
        .dashboardDataEntryFlow(host: host, start: $repairing) { _ in
            Task { repairs = await host.repairs() }
        }
    }
}

#Preview {
    NavigationStack {
        List {
            DashboardConfigSummarySections(host: DashboardPanelsPreviewHost())
        }
    }
}
