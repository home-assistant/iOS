import HADashboardUI
import SwiftUI

/// One issue, as the repairs dialog shows it (`dialog-repairs-issue`), drawn the way the app's
/// settings are: what it is called and who reported it, the version it stops working in, what to
/// do about it, and the buttons to repair it, learn more and ignore it.
struct DashboardRepairsIssueView: View {
    @Environment(\.dashboardPanelStrings) private var strings
    @EnvironmentObject private var context: DashboardContext
    let issue: RepairsIssue
    let page: RepairsPage
    /// Ignores the issue, or stops ignoring it, and says what went wrong.
    let onSetIgnored: (Bool) async -> String?
    /// The flow that fixes it, which has no native version yet.
    let onRepair: () -> Void
    @Environment(\.dismiss) private var dismiss
    @State private var isWorking = false
    @State private var error: String?

    var body: some View {
        List {
            Section {
                header
            }
            if let version = issue.breaksInVersion {
                Section {
                    Label(strings.repairsBreaksInVersion(version), systemSymbol: .exclamationmarkTriangleFill)
                        .foregroundStyle(Color.haWarningColor)
                }
            }
            Section {
                HAMarkdownText(page.description(of: issue))
                if let version = issue.dismissedVersion {
                    Text(strings.repairsIgnoredInVersion(version))
                        .font(.footnote)
                        .foregroundStyle(Color(uiColor: .secondaryLabel))
                }
            }
            Section {
                if issue.isFixable {
                    Button(strings.repairsRepair, action: onRepair)
                }
                if let url = issue.learnMoreURL {
                    Link(destination: url) {
                        Label(strings.repairsLearnMore, systemSymbol: .arrowUpRightSquare)
                    }
                }
                Button {
                    Task {
                        isWorking = true
                        error = await onSetIgnored(!issue.isIgnored)
                        isWorking = false
                        if error == nil {
                            dismiss()
                        }
                    }
                } label: {
                    HStack {
                        Text(issue.isIgnored ? strings.repairsUnignore : strings.repairsIgnore)
                        if isWorking {
                            Spacer()
                            ProgressView()
                        }
                    }
                }
                .disabled(isWorking)
            }
        }
        .listStyle(.insetGrouped)
        .navigationTitle(page.shortTitle(of: issue) ?? strings.repairsRepair)
        .navigationBarTitleDisplayMode(.inline)
        .alert(
            strings.errorLabel,
            isPresented: Binding(get: { error != nil }, set: {
                if !$0 {
                    error = nil
                }
            }),
            presenting: error
        ) { _ in
            Button(strings.okLabel, role: .cancel) {}
        } message: { message in
            Text(message)
        }
    }

    /// The issue's title under its integration's icon, and who reported it.
    private var header: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.one) {
            DashboardIntegrationIcon(domain: issue.issueDomain ?? issue.domain, size: 44)
            Text(page.title(of: issue))
                .font(.title3.bold())
            Text(strings.repairsReportedBy(context.presenter.integrationName(issue.domain)))
                .font(.subheadline)
                .foregroundStyle(Color(uiColor: .secondaryLabel))
        }
        .padding(.vertical, DesignSystem.Spaces.half)
    }
}

#Preview {
    let issue = RepairsIssue(
        domain: "demo",
        issueId: "transmogrifier",
        severity: .error,
        breaksInVersion: "2027.1",
        learnMoreURL: URL(string: "https://www.home-assistant.io")
    )
    NavigationStack {
        DashboardRepairsIssueView(
            issue: issue,
            page: RepairsPage(issues: [issue], translations: [
                "component.demo.issues.transmogrifier.title": "The transmogrifier is deprecated",
                "component.demo.issues.transmogrifier.description": "Replace it with the **frobnicator**.",
            ]),
            onSetIgnored: { _ in nil },
            onRepair: {}
        )
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
