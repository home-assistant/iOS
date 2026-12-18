import HADashboardUI
import SwiftUI

/// The repairs page of Home Assistant's settings (`ha-config-repairs-dashboard`), drawn the way the
/// app's settings are: the issues the integrations raised, the most severe first, the ignored ones
/// only when asked for. An issue opens its details, where it is ignored, learned about, or
/// repaired.
public struct DashboardRepairsPage<Host: DashboardPanelsHost>: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @ObservedObject private var host: Host
    @State private var page: RepairsPage?
    @State private var hasFailed = false
    @State private var showsIgnored = false

    public init(host: Host) {
        self.host = host
    }

    public var body: some View {
        Group {
            if let page {
                list(page)
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: strings.repairsFailed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(strings.repairsTitle)
        .navigationBarTitleDisplayMode(.large)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    // A button with a tick rather than a toggle: a toggle in a bar's menu here does
                    // not take a tap.
                    Button {
                        showsIgnored.toggle()
                    } label: {
                        if showsIgnored {
                            Label(strings.repairsShowIgnored, systemSymbol: .checkmark)
                        } else {
                            Text(strings.repairsShowIgnored)
                        }
                    }
                } label: {
                    Label(strings.repairsTitle, systemSymbol: .ellipsis)
                }
            }
        }
        .task {
            await load()
        }
    }

    private func list(_ page: RepairsPage) -> some View {
        let issues = page.issues(showingIgnored: showsIgnored)
        return List {
            Section {
                if issues.isEmpty {
                    Text(strings.repairsNoRepairs)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
                ForEach(issues) { issue in
                    NavigationLink {
                        DashboardRepairsIssueView(
                            issue: issue,
                            page: page,
                            onSetIgnored: { isIgnored in
                                let error = await host.setIgnored(isIgnored, issue: issue)
                                await load()
                                return error
                            },
                            onRepair: {
                                host.presentUnavailable(
                                    strings.repairsRepair
                                )
                            }
                        )
                        .modifier(host.surroundings())
                    } label: {
                        DashboardRepairsIssueRow(issue: issue, title: page.title(of: issue))
                    }
                }
            }
        }
        .listStyle(.insetGrouped)
        .refreshable {
            await load()
        }
    }

    private func load() async {
        let loaded = await host.repairs()
        hasFailed = loaded == nil
        page = loaded ?? page
    }
}

#Preview {
    NavigationStack {
        DashboardRepairsPage(host: DashboardPanelsPreviewHost())
    }
}
