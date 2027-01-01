import HADashboardUIKit
import SwiftUI

/// An encryption key, spelled out to be read and copied.
struct DashboardBackupKeyText: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    let key: String

    var body: some View {
        HStack(spacing: DesignSystem.Spaces.one) {
            Text(key)
                .haFont(.body.monospaced())
                .textSelection(.enabled)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button(pagesStrings.backup.copy) {
                UIPasteboard.general.string = key
            }
            .buttonStyle(.haBorderless)
            .haTextTint()
        }
    }
}

#Preview {
    List {
        DashboardBackupKeyText(key: "ABCD-EFGH-IJKL-MNOP-QRST-UVWX-YZ12")
    }
}
