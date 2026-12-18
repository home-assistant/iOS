import HADashboardUI
import Shared
import SwiftUI

/// The repairs page of Home Assistant's settings (`ha-config-repairs-dashboard`), drawn the way the
/// app's settings are: the issues the integrations raised, the most severe first, the ignored ones
/// only when asked for. An issue opens its details, where it is ignored, learned about, or
/// repaired.
struct NativeRepairsPage: View {
    @ObservedObject private var viewModel: NativeHomeViewModel
    @State private var page: RepairsPage?
    @State private var hasFailed = false
    @State private var showsIgnored = false

    init(viewModel: NativeHomeViewModel) {
        self.viewModel = viewModel
    }

    var body: some View {
        Group {
            if let page {
                list(page)
            } else if hasFailed {
                HAEmptyStateView(icon: .alertCircleOutlineIcon, description: L10n.NativeHome.Repairs.failed) {}
            } else {
                ProgressView()
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
        .navigationTitle(L10n.NativeHome.Repairs.title)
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
                            Label(L10n.NativeHome.Repairs.showIgnored, systemSymbol: .checkmark)
                        } else {
                            Text(L10n.NativeHome.Repairs.showIgnored)
                        }
                    }
                } label: {
                    Label(L10n.NativeHome.Repairs.title, systemSymbol: .ellipsis)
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
                    Text(L10n.NativeHome.Repairs.noRepairs)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
                ForEach(issues) { issue in
                    NavigationLink {
                        NativeRepairsIssueView(
                            issue: issue,
                            page: page,
                            onSetIgnored: { isIgnored in
                                let error = await viewModel.setIgnored(isIgnored, issue: issue)
                                await load()
                                return error
                            },
                            onRepair: {
                                viewModel.router.present(
                                    unavailable: L10n.NativeHome.Repairs.repair
                                )
                            }
                        )
                        .nativeHomeEnvironment(viewModel)
                    } label: {
                        NativeRepairsIssueRow(issue: issue, title: page.title(of: issue))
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
        let loaded = await viewModel.repairs()
        hasFailed = loaded == nil
        page = loaded ?? page
    }
}

#Preview {
    NavigationStack {
        NativeRepairsPage(viewModel: NativeHomeViewModel(server: ServerFixture.standard))
    }
}
