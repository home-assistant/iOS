import HADashboardUIKit
import SwiftUI

/// A setting's name over what it does, as every row of the backups' settings says it.
struct DashboardBackupLabel: View {
    let title: String
    let description: String

    init(_ title: String, _ description: String) {
        self.title = title
        self.description = description
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(title)
            Text(description)
                .haFont(.footnote)
                .haTextStyle(.secondary)
        }
    }
}

#Preview {
    DashboardBackupLabel("Schedule", "Set how often you want to create a backup.")
}
