import HADashboardUI
import Shared
import SwiftUI

/// A row of the repairs list (`ha-config-repairs`): the integration's icon, what the issue is
/// called, and its severity when it is serious, when and by whom it was raised, and whether it
/// was ignored.
struct NativeRepairsIssueRow: View {
    @EnvironmentObject private var context: DashboardContext
    let issue: RepairsIssue
    let title: String

    var body: some View {
        Label {
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .foregroundStyle(Color(uiColor: issue.isIgnored ? .secondaryLabel : .label))
                supporting
                    .font(.subheadline)
                    .foregroundStyle(Color(uiColor: .secondaryLabel))
            }
        } icon: {
            NativeRepairsIssueIcon(domain: issue.issueDomain ?? issue.domain)
                .opacity(issue.isIgnored ? 0.5 : 1)
        }
    }

    /// "Error · 2 days ago by Demo · Ignored in version 2026.12.0".
    private var supporting: Text {
        var parts: [Text] = []
        if issue.severity.isSaid {
            parts
                .append(
                    Text(
                        issue.severity == .critical ? L10n.NativeHome.Repairs.critical : L10n.NativeHome.Repairs
                            .error
                    )
                    .foregroundColor(.haErrorColor)
                )
        }
        if let createdBy {
            parts.append(Text(createdBy))
        }
        if issue.isIgnored, let version = issue.dismissedVersion {
            parts.append(Text(L10n.NativeHome.Repairs.ignoredInVersionShort(version)))
        }
        return parts.dropFirst().reduce(parts.first ?? Text(verbatim: "")) { line, part in
            line + Text(DashboardEntityPresenter.separator) + part
        }
    }

    /// `created_at_by`: "2 days ago by Demo", the date capitalized.
    private var createdBy: String? {
        guard let created = issue.created else {
            return nil
        }
        let formatter = RelativeDateTimeFormatter()
        formatter.locale = context.presenter.language
        let date = formatter.localizedString(for: created, relativeTo: Date())
        let capitalized = date.prefix(1).uppercased() + date.dropFirst()
        return L10n.NativeHome.Repairs.createdAtBy(capitalized, context.presenter.integrationName(issue.domain))
    }
}

#Preview {
    List {
        NativeRepairsIssueRow(
            issue: RepairsIssue(domain: "demo", issueId: "transmogrifier", severity: .error, created: Date()),
            title: "The transmogrifier is deprecated"
        )
    }
    .environmentObject(DashboardPreviewFixtures.context)
}
