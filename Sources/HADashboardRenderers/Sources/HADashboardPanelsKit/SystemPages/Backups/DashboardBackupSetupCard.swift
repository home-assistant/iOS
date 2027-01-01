import HADashboardUIKit
import SwiftUI

/// What backups are for and the button that sets them up, while they are not
/// (`ha-backup-overview-onboarding`).
struct DashboardBackupSetupCard: View {
    @Environment(\.dashboardSystemPagesStrings) private var pagesStrings
    let onSetUp: () -> Void

    private var strings: SystemPagesBackupStrings {
        pagesStrings.backup
    }

    var body: some View {
        VStack(alignment: .leading, spacing: DesignSystem.Spaces.two) {
            Label {
                Text(strings.setupTitle)
                    .haFont(.headline)
            } icon: {
                MaterialDesignIconsImage(icon: .informationOutlineIcon, size: 24)
                    .foregroundStyle(Color.haPrimary)
            }
            Text(strings.setupDescription)
                .haFont(.subheadline)
                .fixedSize(horizontal: false, vertical: true)
            Button(action: onSetUp) {
                Text(strings.setupTitle)
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.primaryButton)
        }
        .padding(.vertical, DesignSystem.Spaces.one)
    }
}

#Preview {
    List {
        DashboardBackupSetupCard {}
    }
}
