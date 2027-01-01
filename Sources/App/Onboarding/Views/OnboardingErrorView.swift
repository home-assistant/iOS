import HAKit
import SFSafeSymbols
import Shared
import SwiftUI

struct OnboardingErrorView: View {
    @Environment(\.openURL) private var openURL
    @State private var viewAppeared: Bool = false
    @State private var logsShare: ShareWrapper?
    @State private var isExportingLogs = false

    let error: Error

    var body: some View {
        VStack(spacing: DesignSystem.Spaces.two) {
            Text(verbatim: L10n.Onboarding.ConnectionError.title)
                .font(.title.bold())
            Image(systemSymbol: .xmarkCircleFill)
                .font(.system(size: 60))
                .foregroundStyle(.white, .red)
            ScrollView {
                errorContent
            }
            VStack {
                exportLogsView
                Button(L10n.Onboarding.ConnectionError.moreInfoButton) {
                    if let url = documentationURL(for: error) {
                        openURL(url)
                    } else {
                        Current.Log.error("Failed to create documentation URL for error: \(error)")
                    }
                }
                .buttonStyle(.secondaryButton)
            }
        }
        .onAppear {
            viewAppeared = true
        }
    }

    private var errorContent: some View {
        var errorComponents: [NSAttributedString] = [
            NSAttributedString(string: error.localizedDescription),
        ]

        if let error = error as? OnboardingAuthError {
            if let code = error.errorCode {
                errorComponents.append(errorCode(code))
            }

            if let source = error.responseString {
                let font: UIFont

                font = .monospacedSystemFont(ofSize: 14.0, weight: .regular)

                errorComponents.append(NSAttributedString(
                    string: source,
                    attributes: [.font: font]
                ))
            }
        } else {
            let nsError = error as NSError
            errorComponents.append(errorCode(String(format: "%@ %d", nsError.domain, nsError.code)))
        }

        return VStack {
            ForEach(errorComponents, id: \.self) { error in
                Text(AttributedString(error))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .padding()
    }

    private func errorCode(_ value: String) -> NSAttributedString {
        NSAttributedString(string: L10n.Onboarding.ConnectionTestResult.errorCode + "\n" + value)
    }

    /// The archive is built when the button is tapped, not each time the screen is drawn.
    private var exportLogsView: some View {
        Button(Current.Log.exportTitle) {
            isExportingLogs = true
            Task {
                logsShare = await LogsExporter.export()
                isExportingLogs = false
            }
        }
        .buttonStyle(.primaryButton)
        // One archive at a time: a second tap would build another and share it over the first.
        .disabled(isExportingLogs)
        // On the button, which is where the share sheet points to on an iPad.
        .shareSheet(item: $logsShare)
        .padding(.horizontal)
    }

    private func documentationURL(for error: Error) -> URL? {
        var string = AppConstants.WebURLs.companionAppDocsTroubleshooting.absoluteString

        if let error = error as? OnboardingAuthError {
            string += "#\(error.kind.documentationAnchor)"
        }

        return URL(string: string)
    }
}

#Preview {
    OnboardingErrorView(error: HAError.internal(debugDescription: ""))
}
