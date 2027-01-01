import HADashboardUIKit
import SwiftUI

/// The row the emergency kit is downloaded from: why to keep it, and the button that shares the
/// file.
struct DashboardBackupKitRow<Host: DashboardSystemPagesHost>: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    @ObservedObject private var host: Host
    private let key: String
    private let isOldKey: Bool
    @State private var share: DashboardShareItem?
    @State private var failure: String?

    /// - Parameter isOldKey: Whether the key is the one about to be replaced, which the row and
    ///   the file say.
    init(host: Host, key: String, isOldKey: Bool = false) {
        self.host = host
        self.key = key
        self.isOldKey = isOldKey
    }

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            DashboardBackupLabel(isOldKey ? strings.kitDownloadOld : strings.kitDownload, strings.kitDescription)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(strings.download) {
                Task {
                    await download()
                }
            }
            .buttonStyle(.haBorderless)
            .haTextTint()
        }
        .dashboardShareSheet(item: $share)
        .systemPagesFailureAlert($failure)
    }

    private func download() async {
        do {
            let file = try await DashboardBackupEmergencyKitFile.make(
                key: key,
                isOldKey: isOldKey,
                host: host,
                words: strings.emergencyKit
            )
            share = DashboardShareItem(items: [file])
        } catch {
            failure = error.localizedDescription
        }
    }
}

#Preview {
    List {
        DashboardBackupKitRow(host: DashboardSystemPagesPreviewHost(), key: "ABCD-EFGH")
    }
}
