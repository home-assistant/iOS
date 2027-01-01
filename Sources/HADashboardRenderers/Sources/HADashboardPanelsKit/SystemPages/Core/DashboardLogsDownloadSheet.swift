import HADashboardUIKit
import SwiftUI

/// How many lines of a log to download (`dialog-download-logs`), on a server with a Supervisor: a
/// sheet with the counts the frontend offers, and the button that opens the download.
struct DashboardLogsDownloadSheet<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardPanelStrings) private var panelStrings
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @Environment(\.dismiss) private var dismiss
    @Environment(\.openURL) private var openURL
    @ObservedObject var host: Host
    let provider: String
    /// The dialog's subtitle: whose log it is.
    let providerName: String
    @State private var lineCount = LogsPaths.defaultDownloadLineCount
    @State private var isSigning = false
    @State private var failure: String?

    private var strings: SystemPagesCoreStrings {
        pagesStrings.core
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
                    Text(providerName)
                        .haFont(.subheadline)
                        .haTextStyle(.secondary)
                    Text("\(strings.logsSelectNumberOfLines):")
                    HASelect(
                        label: strings.logsLines,
                        options: LogsPaths.downloadLineCounts.map { HASelectOption(id: $0, title: String($0)) },
                        selection: $lineCount
                    )
                    if let failure {
                        HAAlertView(failure, alertType: .error)
                    }
                }
                .padding(DesignSystem.Spaces.two)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
            .navigationTitle(strings.logsDownload)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    CloseButton()
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button(strings.download) {
                        Task {
                            await download()
                        }
                    }
                    .disabled(isSigning)
                }
            }
        }
        .haSoftTopEdge()
        .presentationDetents([.medium])
    }

    /// `getHassioLogDownloadLinesUrl`, signed, opened; then the sheet closes.
    private func download() async {
        isSigning = true
        defer { isSigning = false }
        let path = LogsPaths.supervisorLog(provider: provider, lines: lineCount)
        switch await DashboardLogsDownload.url(of: path, host: host) {
        case let .success(url):
            openURL(url)
            dismiss()
        case let .failure(error):
            failure = error.message ?? panelStrings.errorLabel
        }
    }
}

#Preview {
    DashboardLogsDownloadSheet(
        host: DashboardSystemPagesPreviewHost(),
        provider: "supervisor",
        providerName: "Supervisor"
    )
}
